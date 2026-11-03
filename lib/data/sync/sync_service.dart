import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:verger/core/line_codes.dart';
import 'package:verger/data/api/verger_api.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/sync/image_files.dart';
import 'package:verger/data/sync/sync_store.dart';

/// Outcome of one sync run.
class SyncReport {
  int pushed = 0;
  int pulled = 0;
  int imagesUploaded = 0;
  int imagesDownloaded = 0;

  /// Rows or images the server refused, in a readable form.
  final problems = <String>[];

  bool get hasProblems => problems.isNotEmpty;
}

/// Dates as ISO 8601 UTC strings, like the API.
class _ApiSerializer extends ValueSerializer {
  const _ApiSerializer();

  static const _defaults = ValueSerializer.defaults();

  @override
  T fromJson<T>(dynamic json) {
    if (json is String && <T>[] is List<DateTime?>) {
      return DateTime.parse(json).toLocal() as T;
    }
    return _defaults.fromJson<T>(json);
  }

  @override
  dynamic toJson<T>(T value) => value is DateTime
      ? value.toUtc().toIso8601String()
      : _defaults.toJson(value);
}

const _serializer = _ApiSerializer();

/// How one synced table maps to the API (same name on both sides).
class _Table<D extends DataClass> {
  final String name;
  final TableInfo<Table, D> table;
  final D Function(Map<String, dynamic> json, {ValueSerializer? serializer})
  fromJson;

  /// SQL condition (one `?` = user id) selecting the rows of a user.
  final String ownerFilter;
  final bool hasUserId;

  /// Server image id field → local path field.
  final Map<String, String> images;

  const _Table({
    required this.name,
    required this.table,
    required this.fromJson,
    required this.ownerFilter,
    this.hasUserId = false,
    this.images = const {},
  });
}

/// Offline-first synchronisation with `verger_back`
/// (see its README, "Sync protocol" and "Images").
class SyncService {
  final AppDatabase db;
  final VergerApi api;
  final SyncStore store;
  final ImageFiles files;

  Future<SyncReport>? _running;

  SyncService({
    required this.db,
    required this.api,
    required this.store,
    ImageFiles? files,
  }) : files = files ?? ImageFiles();

  /// Parents first: the order the server returns and expects.
  late final List<_Table> _tables = [
    _Table<Fruit>(
      name: 'fruits',
      table: db.fruits,
      fromJson: Fruit.fromJson,
      ownerFilter: 'user_id = ?',
      hasUserId: true,
      images: const {'illustrationImageId': 'illustrationPath'},
    ),
    _Table<Orchard>(
      name: 'orchards',
      table: db.orchards,
      fromJson: Orchard.fromJson,
      ownerFilter: 'user_id = ?',
      hasUserId: true,
      images: const {
        'illustrationImageId': 'illustrationPath',
        'mapImageId': 'mapPath',
      },
    ),
    _Table<Line>(
      name: 'lines',
      table: db.lines,
      fromJson: Line.fromJson,
      ownerFilter: 'orchard_id IN (SELECT id FROM orchards WHERE user_id = ?)',
    ),
    _Table<Tree>(
      name: 'trees',
      table: db.trees,
      fromJson: Tree.fromJson,
      ownerFilter:
          'line_id IN (SELECT l.id FROM lines l '
          'JOIN orchards o ON o.id = l.orchard_id WHERE o.user_id = ?)',
    ),
    _Table<Comment>(
      name: 'comments',
      table: db.comments,
      fromJson: Comment.fromJson,
      ownerFilter:
          'tree_id IN (SELECT t.id FROM trees t '
          'JOIN lines l ON l.id = t.line_id '
          'JOIN orchards o ON o.id = l.orchard_id WHERE o.user_id = ?)',
    ),
    _Table<Note>(
      name: 'notes',
      table: db.notes,
      fromJson: Note.fromJson,
      ownerFilter: 'user_id = ?',
      hasUserId: true,
    ),
  ];

  _Table _table(String name) => _tables.firstWhere((t) => t.name == name);

  /// Number of local rows of [userId] not yet accepted by the server.
  Future<int> pendingCount(String userId) async {
    var count = 0;
    for (final t in _tables) {
      final row = await db
          .customSelect(
            'SELECT COUNT(*) AS c FROM ${t.name} '
            'WHERE sync_status <> ? AND ${t.ownerFilter}',
            variables: [
              Variable.withInt(SyncStatus.synced.index),
              Variable.withString(userId),
            ],
            readsFrom: {t.table},
          )
          .getSingle();
      count += row.read<int>('c');
    }
    return count;
  }

  /// Push, images, pull. Concurrent calls share the same run.
  Future<SyncReport> sync(String userId) =>
      _running ??= _sync(userId).whenComplete(() => _running = null);

  Future<SyncReport> _sync(String userId) async {
    final report = SyncReport();
    final resolve = await files.resolver();
    await _push(userId, report, resolve);
    await _deleteImages(userId, report);
    await _uploadImages(userId, report);
    await _pull(userId, report, resolve);
    await _downloadImages(userId, report);
    await store.writeLastSync(userId, DateTime.now());
    return report;
  }

  // --- Push ---

  Future<void> _push(
    String userId,
    SyncReport report,
    String Function(String) resolve,
  ) async {
    final body = <String, dynamic>{};
    // table → id → updatedAt sent, to only mark unchanged rows as synced.
    final sent = <String, Map<String, DateTime>>{};
    for (final t in _tables) {
      final rows = await db
          .customSelect(
            'SELECT * FROM ${t.name} WHERE sync_status <> ? AND ${t.ownerFilter}',
            variables: [
              Variable.withInt(SyncStatus.synced.index),
              Variable.withString(userId),
            ],
            readsFrom: {t.table},
          )
          .get();
      final jsons = <Map<String, dynamic>>[];
      for (final raw in rows) {
        final row = await t.table.map(raw.data);
        jsons.add(row.toJson(serializer: _serializer));
      }
      if (t.name == 'lines') _orderLinesForPush(jsons);
      final records = <Map<String, dynamic>>[];
      final versions = <String, DateTime>{};
      for (final json in jsons) {
        versions[json['id'] as String] = _serializer.fromJson<DateTime>(
          json['updatedAt'],
        );
        records.add(_toServer(t, json));
      }
      if (records.isNotEmpty) {
        body[t.name] = records;
        sent[t.name] = versions;
      }
    }
    if (body.isEmpty) return;

    final response = await api.push(body);
    final accepted = {
      for (final id in response['accepted'] as List<dynamic>) '$id',
    };
    await db.transaction(() async {
      for (final MapEntry(key: name, value: versions) in sent.entries) {
        final t = _table(name);
        for (final MapEntry(key: id, value: updatedAt) in versions.entries) {
          if (!accepted.contains(id)) continue;
          report.pushed++;
          // Unchanged since sent? Otherwise it stays pending for next time.
          await db.customUpdate(
            'UPDATE ${t.name} SET sync_status = ? WHERE id = ? AND updated_at = ?',
            variables: [
              Variable.withInt(SyncStatus.synced.index),
              Variable.withString(id),
              Variable<DateTime>(updatedAt),
            ],
            updates: {t.table},
          );
        }
      }
      for (final rejected in response['rejected'] as List<dynamic>) {
        final r = rejected as Map<String, dynamic>;
        final t = _table(r['table'] as String);
        final record = r['serverRecord'];
        if (r['reason'] == 'stale' && record is Map<String, dynamic>) {
          // The server copy wins (newer, or deleted for good).
          await _upsert(t, record, userId, resolve);
        } else {
          report.problems.add(
            '${t.name} ${r['id']}: ${r['message'] ?? r['reason']}',
          );
        }
      }
    });
  }

  /// The server checks the (orchard, code) uniqueness row by row, in the
  /// order received. After "insert before B", B→C and C→D are pending with
  /// the new B: send renamed lines from the highest code down, then new
  /// lines, so each code is free when its row arrives.
  static void _orderLinesForPush(List<Map<String, dynamic>> lines) {
    int rank(Map<String, dynamic> line) =>
        line['syncStatus'] == SyncStatus.pendingCreate.index ? 1 : 0;
    lines.sort((a, b) {
      final byKind = rank(a).compareTo(rank(b));
      if (byKind != 0) return byKind;
      return lineIndexFromCode(
        b['code'] as String,
      ).compareTo(lineIndexFromCode(a['code'] as String));
    });
  }

  Map<String, dynamic> _toServer(_Table t, Map<String, dynamic> json) {
    final out = Map<String, dynamic>.of(json)
      ..remove('syncStatus')
      ..remove('userId');
    for (final MapEntry(key: idKey, value: pathKey) in t.images.entries) {
      out[idKey] = ImageFiles.idOf(out.remove(pathKey) as String?);
    }
    return out;
  }

  Future<void> _upsert(
    _Table t,
    Map<String, dynamic> record,
    String userId,
    String Function(String) resolve,
  ) async {
    final json = Map<String, dynamic>.of(record)
      ..['syncStatus'] = SyncStatus.synced.index;
    if (t.hasUserId) json['userId'] = userId;
    for (final MapEntry(key: idKey, value: pathKey) in t.images.entries) {
      final id = json.remove(idKey) as String?;
      json[pathKey] = id == null ? null : resolve(id);
    }
    final row = t.fromJson(json, serializer: _serializer);
    await db.into(t.table).insertOnConflictUpdate(row as Insertable<DataClass>);
  }

  // --- Pull ---

  Future<void> _pull(
    String userId,
    SyncReport report,
    String Function(String) resolve,
  ) async {
    final cursor = await store.readCursor(userId);
    final response = await api.pull(cursor);
    final changes = response['changes'] as Map<String, dynamic>? ?? const {};
    var complete = true;

    await db.transaction(() async {
      for (final t in _tables) {
        final records = [
          for (final r in changes[t.name] as List<dynamic>? ?? const [])
            r as Map<String, dynamic>,
        ];
        // Local edits not pushed yet win until the next push.
        final toApply = <Map<String, dynamic>>[];
        for (final record in records) {
          final status = await _localStatus(t, record['id'] as String);
          if (status == null || status == SyncStatus.synced.index) {
            toApply.add(record);
          }
        }
        if (t.name == 'lines') await _freeLineCodes(toApply);
        for (final record in toApply) {
          try {
            await _upsert(t, record, userId, resolve);
            report.pulled++;
          } on Object catch (e) {
            complete = false;
            report.problems.add('${t.name} ${record['id']}: $e');
          }
        }
      }
    });

    // A failed row must come back with the next pull: keep the old cursor.
    if (complete) {
      await store.writeCursor(userId, (response['cursor'] as num).toInt());
    }
  }

  Future<int?> _localStatus(_Table t, String id) async {
    final row = await db
        .customSelect(
          'SELECT sync_status FROM ${t.name} WHERE id = ?',
          variables: [Variable.withString(id)],
          readsFrom: {t.table},
        )
        .getSingleOrNull();
    return row?.read<int>('sync_status');
  }

  /// Codes are unique per orchard and inserting a line shifts the next ones
  /// (B → C, C → D…): park the codes of the incoming lines first so the
  /// shifted rows never collide with each other.
  Future<void> _freeLineCodes(List<Map<String, dynamic>> lines) async {
    for (final line in lines) {
      await db.customUpdate(
        "UPDATE lines SET code = '~' || id WHERE id = ?",
        variables: [Variable.withString(line['id'] as String)],
        updates: {db.lines},
      );
    }
  }

  // --- Images ---

  /// Local image files of the user's live rows: id → path.
  Future<Map<String, String>> _referencedImages(String userId) async {
    final paths = <String>[];
    for (final (table, columns) in [
      ('fruits', ['illustration_path']),
      ('orchards', ['illustration_path', 'map_path']),
    ]) {
      final rows = await db
          .customSelect(
            'SELECT ${columns.join(', ')} FROM $table '
            'WHERE user_id = ? AND deleted_at IS NULL',
            variables: [Variable.withString(userId)],
          )
          .get();
      for (final row in rows) {
        for (final column in columns) {
          final path = row.read<String?>(column);
          if (path != null) paths.add(path);
        }
      }
    }
    final images = <String, String>{};
    for (final path in paths) {
      final id = ImageFiles.idOf(path);
      if (id != null) images[id] = path;
    }
    return images;
  }

  Future<void> _uploadImages(String userId, SyncReport report) async {
    final local = Map.of(await _referencedImages(userId))
      ..removeWhere((_, path) => !File(path).existsSync());
    final ids = local.keys.toList();
    for (var i = 0; i < ids.length; i += 1000) {
      final chunk = ids.sublist(
        i,
        i + 1000 > ids.length ? ids.length : i + 1000,
      );
      for (final id in await api.missingImages(chunk)) {
        final path = local[id];
        if (path == null) continue;
        try {
          await api.uploadImage(id, await File(path).readAsBytes());
          report.imagesUploaded++;
        } on ApiException catch (e) {
          report.problems.add('image $id: ${e.message}');
        }
      }
    }
  }

  Future<void> _downloadImages(String userId, SyncReport report) async {
    final referenced = await _referencedImages(userId);
    for (final MapEntry(key: id, value: path) in referenced.entries) {
      if (File(path).existsSync()) continue;
      final image = await api.downloadImage(id);
      // 404: the other device has not uploaded it yet, retried next sync.
      if (image == null) continue;
      await File(path).writeAsBytes(image.bytes, flush: true);
      report.imagesDownloaded++;
    }
  }

  Future<void> _deleteImages(String userId, SyncReport report) async {
    final stillUsed = (await _referencedImages(userId)).keys.toSet();
    for (final id in await store.pendingImageDeletions()) {
      if (!stillUsed.contains(id)) {
        try {
          await api.deleteImage(id);
        } on ApiException catch (e) {
          debugPrint('Image $id not deleted: $e');
          continue;
        }
      }
      await store.removeImageDeletion(id);
    }
  }
}
