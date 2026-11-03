import 'dart:async';

import 'package:drift/drift.dart' show TableUpdate;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verger/core/app_config.dart';
import 'package:verger/data/api/verger_api.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/sync/sync_service.dart';
import 'package:verger/state/auth/auth_cubit.dart';

enum SyncPhase {
  /// The account is not linked to the server (needs the password once).
  notConnected,
  idle,
  syncing,

  /// Server unreachable: changes stay on the phone until next time.
  offline,
  error,
}

class SyncState {
  final SyncPhase phase;
  final DateTime? lastSyncAt;

  /// Local changes not yet accepted by the server.
  final int pending;
  final String? message;

  /// Rows / images the server refused during the last sync.
  final List<String> problems;

  const SyncState({
    this.phase = SyncPhase.notConnected,
    this.lastSyncAt,
    this.pending = 0,
    this.message,
    this.problems = const [],
  });

  SyncState copyWith({
    SyncPhase? phase,
    DateTime? lastSyncAt,
    int? pending,
    String? message,
    List<String>? problems,
  }) => SyncState(
    phase: phase ?? this.phase,
    lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    pending: pending ?? this.pending,
    message: message,
    problems: problems ?? this.problems,
  );
}

/// Runs the sync: after login, when the app comes back, a few seconds after
/// local changes, periodically, and on demand.
class SyncCubit extends Cubit<SyncState> {
  final SyncService _service;
  final AuthRepository _auth;
  final AppDatabase _db;
  final AppConfig _config;

  late final StreamSubscription<AuthState> _authSub;
  late final StreamSubscription<User> _linkSub;
  StreamSubscription<Set<TableUpdate>>? _dbSub;
  AppLifecycleListener? _lifecycle;
  Timer? _periodic;
  Timer? _debounce;
  String? _userId;

  SyncCubit({
    required SyncService service,
    required AuthRepository auth,
    required AuthCubit authCubit,
    required AppDatabase db,
    required AppConfig config,
  }) : _service = service,
       _auth = auth,
       _db = db,
       _config = config,
       super(const SyncState()) {
    _authSub = authCubit.stream.listen(_onAuth);
    _onAuth(authCubit.state);
    _linkSub = _auth.serverLinked.listen((_) => syncNow());
  }

  void _onAuth(AuthState auth) {
    if (auth is Authenticated) {
      if (auth.user.id != _userId) _start(auth.user.id);
    } else if (auth is Unauthenticated) {
      _stop();
    }
  }

  Future<void> _start(String userId) async {
    _stop();
    _userId = userId;
    _periodic = Timer.periodic(_config.syncInterval, (_) => syncNow());
    _dbSub = _db.tableUpdates().listen((_) {
      _debounce?.cancel();
      _debounce = Timer(_config.syncDebounce, _syncIfPending);
    });
    _lifecycle = AppLifecycleListener(onResume: syncNow);
    final lastSync = await _service.store.readLastSync(userId);
    if (!isClosed) emit(state.copyWith(lastSyncAt: lastSync));
    await syncNow();
  }

  void _stop() {
    _userId = null;
    _periodic?.cancel();
    _debounce?.cancel();
    _dbSub?.cancel();
    _dbSub = null;
    _lifecycle?.dispose();
    _lifecycle = null;
    if (!isClosed) emit(const SyncState());
  }

  /// Sync writes only mark rows as synced, so this cannot loop.
  Future<void> _syncIfPending() async {
    final userId = _userId;
    if (userId == null || state.phase == SyncPhase.syncing) return;
    final pending = await _service.pendingCount(userId);
    if (isClosed) return;
    emit(state.copyWith(pending: pending, phase: state.phase));
    if (pending > 0) await syncNow();
  }

  Future<void> syncNow() async {
    final userId = _userId;
    if (userId == null || isClosed || state.phase == SyncPhase.syncing) {
      return;
    }
    if (!await _auth.isLinkedToServer) {
      emit(
        state.copyWith(
          phase: SyncPhase.notConnected,
          pending: await _service.pendingCount(userId),
          message: _auth.lastLinkError,
        ),
      );
      return;
    }
    emit(state.copyWith(phase: SyncPhase.syncing));
    try {
      final report = await _service.sync(userId);
      if (isClosed) return;
      emit(
        state.copyWith(
          phase: SyncPhase.idle,
          lastSyncAt: DateTime.now(),
          problems: report.problems,
          pending: await _service.pendingCount(userId),
        ),
      );
    } on NetworkException {
      _emitFailure(SyncPhase.offline, 'Serveur injoignable');
    } on SessionExpiredException {
      _emitFailure(
        SyncPhase.notConnected,
        'Session expirée : reconnectez-vous au serveur',
      );
    } on ApiException catch (e) {
      _emitFailure(SyncPhase.error, e.message);
    } on Object catch (e) {
      _emitFailure(SyncPhase.error, '$e');
    }
  }

  void _emitFailure(SyncPhase phase, String message) {
    if (!isClosed) emit(state.copyWith(phase: phase, message: message));
  }

  /// Links the current account to the server (asks the password once).
  /// Throws an [AppException] with a readable message.
  Future<void> connect(String password) async {
    final userId = _userId;
    if (userId == null) return;
    await _auth.connectToServer(userId, password);
    // syncNow runs from the serverLinked event.
  }

  /// Same for a Google account: Google proves it instead of a password.
  /// Closing the Google picker does nothing.
  Future<void> connectWithGoogle() async {
    final userId = _userId;
    if (userId == null) return;
    try {
      await _auth.connectWithGoogle(userId);
    } on GoogleSignInCanceledException {
      return;
    }
  }

  @override
  Future<void> close() async {
    _stop();
    await _authSub.cancel();
    await _linkSub.cancel();
    return super.close();
  }
}
