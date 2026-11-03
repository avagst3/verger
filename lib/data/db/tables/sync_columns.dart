import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Synchronisation state of a local row with a (future) remote backend.
enum SyncStatus { pendingCreate, pendingUpdate, pendingDelete, synced }

/// Columns shared by every table so the schema is ready for offline-first sync:
/// client-generated UUID ids, timestamps, soft delete and a sync flag.
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncStatus => intEnum<SyncStatus>().withDefault(
    Constant(SyncStatus.pendingCreate.index),
  )();
}

/// A row never pushed to the server stays [SyncStatus.pendingCreate].
SyncStatus nextStatusOnUpdate(SyncStatus current) =>
    current == SyncStatus.pendingCreate
    ? SyncStatus.pendingCreate
    : SyncStatus.pendingUpdate;
