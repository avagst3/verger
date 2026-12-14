import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sq;
import 'package:uuid/uuid.dart';
import 'package:verger/core/fruit_types.dart';
import 'package:verger/core/line_codes.dart';
import 'package:verger/core/month_range.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/sync/image_files.dart';

/// Summary of a detected v1 (`db.sqlite`) database.
class LegacyDbSummary {
  final int orchards;
  final int fruits;
  final int trees;
  final int comments;
  final String dbPath;

  const LegacyDbSummary({
    required this.orchards,
    required this.fruits,
    required this.trees,
    required this.comments,
    required this.dbPath,
  });

  bool get isEmpty =>
      orchards == 0 && fruits == 0 && trees == 0 && comments == 0;
}

/// Outcome of migrating a v1 database into v2.
class LegacyMigrationReport {
  final int orchards;
  final int fruits;
  final int lines;
  final int trees;
  final int comments;
  final int imagesCopied;
  final int imagesMissing;
  final String backupPath;
  final String? externalBackupPath;

  const LegacyMigrationReport({
    required this.orchards,
    required this.fruits,
    required this.lines,
    required this.trees,
    required this.comments,
    required this.imagesCopied,
    required this.imagesMissing,
    required this.backupPath,
    this.externalBackupPath,
  });
}

/// Detects, backs up (`db.old`), and migrates data + images from the v1
/// (`master` branch) SQLite database (`db.sqlite`) into the v2 [AppDatabase].
class LegacyMigrationService {
  static const legacyFileName = 'db.sqlite';
  static const backupFileName = 'db.old';

  final AppDatabase _db;
  final Future<Directory> Function() _documentsDir;
  final Future<Directory?> Function() _externalBackupDir;

  LegacyMigrationService(
    this._db, {
    Future<Directory> Function()? documentsDir,
    Future<Directory?> Function()? externalBackupDir,
  }) : _documentsDir = documentsDir ?? getApplicationDocumentsDirectory,
       _externalBackupDir = externalBackupDir ?? _defaultExternalDir;

  static Future<Directory?> _defaultExternalDir() async {
    try {
      return await getExternalStorageDirectory();
    } on Object {
      return null;
    }
  }

  /// Returns a [LegacyDbSummary] when `<documents>/db.sqlite` exists and
  /// contains v1 tables (`orchard`, `fruits`, `trees`, `comment`).
  Future<LegacyDbSummary?> detectLegacyDatabase() async {
    final docs = await _documentsDir();
    final dbFile = File(p.join(docs.path, legacyFileName));
    if (!dbFile.existsSync()) return null;

    sq.Database? legacyDb;
    try {
      legacyDb = sq.sqlite3.open(dbFile.path, mode: sq.OpenMode.readOnly);
      final tables = _existingTables(legacyDb);
      if (!tables.contains('orchard') &&
          !tables.contains('fruits') &&
          !tables.contains('trees')) {
        return null;
      }
      return LegacyDbSummary(
        orchards: _countRows(legacyDb, tables, 'orchard'),
        fruits: _countRows(legacyDb, tables, 'fruits'),
        trees: _countRows(legacyDb, tables, 'trees'),
        comments: _countRows(legacyDb, tables, 'comment'),
        dbPath: dbFile.path,
      );
    } on Object {
      return null;
    } finally {
      legacyDb?.close();
    }
  }

  /// Copies `db.sqlite` (and `-wal` / `-shm` if present) to `db.old` in the
  /// app documents directory and best-effort to external storage (Android).
  Future<(String, String?)> backupLegacyDatabase() async {
    final docs = await _documentsDir();
    final src = File(p.join(docs.path, legacyFileName));
    if (!src.existsSync()) {
      throw StateError('Ancienne base de données introuvable (${src.path})');
    }

    final backupPath = await _copyBackupSet(src, docs);

    String? externalBackupPath;
    try {
      final extDir = await _externalBackupDir();
      if (extDir != null) {
        await extDir.create(recursive: true);
        externalBackupPath = await _copyBackupSet(src, extDir);
      }
    } on Object {
      externalBackupPath = null;
    }

    return (backupPath, externalBackupPath);
  }

  Future<String> _copyBackupSet(File src, Directory targetDir) async {
    final target = File(p.join(targetDir.path, backupFileName));
    if (target.existsSync()) {
      // Preserve an earlier backup if a previous migration attempt failed.
      final prev = File(
        p.join(
          targetDir.path,
          '$backupFileName.${DateTime.now().millisecondsSinceEpoch}',
        ),
      );
      await target.copy(prev.path);
    }
    await src.copy(target.path);

    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = File('${src.path}$suffix');
      if (sidecar.existsSync()) {
        await sidecar.copy('${target.path}$suffix');
      }
    }
    return target.path;
  }

  /// Backs up `db.sqlite` to `db.old`, copies legacy images, imports all
  /// records into v2 for [userId] with `SyncStatus.pendingCreate`, and removes
  /// `db.sqlite` on success while preserving `db.old`.
  Future<LegacyMigrationReport> migrate(String userId) async {
    final docs = await _documentsDir();
    final dbFile = File(p.join(docs.path, legacyFileName));
    if (!dbFile.existsSync()) {
      throw StateError('Ancienne base de données introuvable');
    }

    // 1. Always back up first so `db.old` exists even if anything fails later.
    final (backupPath, externalBackupPath) = await backupLegacyDatabase();

    // 2. Read all legacy rows from `db.sqlite` (read-only).
    final _LegacySnapshot snapshot;
    sq.Database? legacyDb;
    try {
      legacyDb = sq.sqlite3.open(dbFile.path, mode: sq.OpenMode.readOnly);
      snapshot = _readSnapshot(legacyDb);
    } finally {
      legacyDb?.close();
    }

    // 3. Copy referenced images into `<docs>/images/<uuid>.<ext>`.
    final imagesDir = Directory(p.join(docs.path, 'images'));
    await imagesDir.create(recursive: true);
    final createdImages = <File>[];
    var imagesCopied = 0;
    var imagesMissing = 0;

    Future<String?> migrateImage(String? rawPath) async {
      if (rawPath == null || rawPath.trim().isEmpty) return null;
      final src = File(rawPath.trim());
      if (!src.existsSync()) {
        imagesMissing++;
        return null;
      }
      final existingId = ImageFiles.idOf(src.path);
      final id = existingId ?? const Uuid().v4();
      final ext = p.extension(src.path).isEmpty ? '.jpg' : p.extension(src.path);
      final dest = File(p.join(imagesDir.path, '$id$ext'));
      if (!dest.existsSync()) {
        await src.copy(dest.path);
        createdImages.add(dest);
      }
      imagesCopied++;
      return dest.path;
    }

    final fruitImagePaths = <int, String?>{};
    for (final f in snapshot.fruits) {
      fruitImagePaths[f.id] = await migrateImage(f.illustrationPath);
    }
    final orchardIllustrationPaths = <int, String?>{};
    final orchardMapPaths = <int, String?>{};
    for (final o in snapshot.orchards) {
      orchardIllustrationPaths[o.id] = await migrateImage(o.illustrationPath);
      orchardMapPaths[o.id] = await migrateImage(o.mapPath);
    }

    var migratedFruits = 0;
    var migratedOrchards = 0;
    var migratedLines = 0;
    var migratedTrees = 0;
    var migratedComments = 0;

    try {
      await _db.transaction(() async {
        final fruitIdMap = <int, String>{};
        for (final f in snapshot.fruits) {
          final id = const Uuid().v4();
          final (mappedType, unmappedTypeNote) = mapLegacyFruitType(f.type);
          final flowering = parseMonthRange(f.timePlant);
          final harvest = parseMonthRange(f.timeRipe);

          final extraNotes = <String>[
            ?unmappedTypeNote,
            if (flowering == null && f.timePlant.trim().isNotEmpty)
              'Floraison : ${f.timePlant.trim()}',
            if (harvest == null && f.timeRipe.trim().isNotEmpty)
              'Récolte : ${f.timeRipe.trim()}',
          ];
          final description = _mergeDescription(f.description, extraNotes);

          await _db
              .into(_db.fruits)
              .insert(
                FruitsCompanion.insert(
                  id: Value(id),
                  userId: userId,
                  name: _clampName(f.name, fallback: 'Fruit'),
                  type: Value(mappedType),
                  floweringFrom: Value(flowering?.from),
                  floweringTo: Value(flowering?.to),
                  harvestFrom: Value(harvest?.from),
                  harvestTo: Value(harvest?.to),
                  description: Value(description),
                  illustrationPath: Value(fruitImagePaths[f.id]),
                  syncStatus: const Value(SyncStatus.pendingCreate),
                ),
              );
          fruitIdMap[f.id] = id;
          migratedFruits++;
        }

        final orchardIdMap = <int, String>{};
        for (final o in snapshot.orchards) {
          final id = const Uuid().v4();
          await _db
              .into(_db.orchards)
              .insert(
                OrchardsCompanion.insert(
                  id: Value(id),
                  userId: userId,
                  name: _clampName(o.name, fallback: 'Verger'),
                  place: o.location.trim(),
                  illustrationPath: Value(orchardIllustrationPaths[o.id]),
                  mapPath: Value(orchardMapPaths[o.id]),
                  syncStatus: const Value(SyncStatus.pendingCreate),
                ),
              );
          orchardIdMap[o.id] = id;
          migratedOrchards++;
        }

        // Group legacy trees by (v1 orchardId, normalized column).
        final treesByOrchard = <int, Map<String, List<_LegacyTree>>>{};
        for (final t in snapshot.trees) {
          if (!orchardIdMap.containsKey(t.orchardId)) continue;
          final rawCol = t.column.trim().toUpperCase();
          treesByOrchard
              .putIfAbsent(t.orchardId, () => {})
              .putIfAbsent(rawCol, () => [])
              .add(t);
        }

        final treeIdMap = <int, String>{};
        for (final MapEntry(key: v1OrchardId, value: byColumn)
            in treesByOrchard.entries) {
          final orchardId = orchardIdMap[v1OrchardId]!;
          final validCodePattern = RegExp(r'^[A-Z]{1,8}$');

          // Reserve valid spreadsheet-like column codes first.
          final usedCodes = <String>{
            for (final col in byColumn.keys)
              if (validCodePattern.hasMatch(col)) col,
          };

          String nextFreeCode() {
            var idx = 0;
            while (true) {
              final candidate = lineCodeFromIndex(idx++);
              if (usedCodes.add(candidate)) return candidate;
            }
          }

          final orderedColumns = byColumn.keys.toList()
            ..sort((a, b) => compareLegacyRows(a, b));

          for (final rawCol in orderedColumns) {
            final isValid = validCodePattern.hasMatch(rawCol);
            final code = isValid ? rawCol : nextFreeCode();
            final lineId = const Uuid().v4();

            await _db
                .into(_db.lines)
                .insert(
                  LinesCompanion.insert(
                    id: Value(lineId),
                    orchardId: orchardId,
                    code: code,
                    syncStatus: const Value(SyncStatus.pendingCreate),
                  ),
                );
            migratedLines++;

            final groupTrees = List<_LegacyTree>.of(byColumn[rawCol]!)
              ..sort((a, b) {
                final cmp = compareLegacyRows(a.row, b.row);
                return cmp != 0 ? cmp : a.id.compareTo(b.id);
              });

            for (var i = 0; i < groupTrees.length; i++) {
              final t = groupTrees[i];
              final position = i + 1;
              final treeId = const Uuid().v4();

              final rawRow = t.row.trim();
              final notes = <String>[
                if (!isValid && rawCol.isNotEmpty)
                  'Ancienne rangée : $rawCol',
                if (rawRow.isNotEmpty && rawRow != '$position')
                  'Ancienne position : $rawRow',
              ];
              final description = _mergeDescription(null, notes);

              await _db
                  .into(_db.trees)
                  .insert(
                    TreesCompanion.insert(
                      id: Value(treeId),
                      lineId: lineId,
                      fruitId: Value(
                        t.fruitId == null ? null : fruitIdMap[t.fruitId!],
                      ),
                      name: _clampName(t.name, fallback: 'Arbre', maxLen: 120),
                      description: Value(description),
                      plantedAt: Value(t.plantedAt),
                      position: position,
                      syncStatus: const Value(SyncStatus.pendingCreate),
                    ),
                  );
              treeIdMap[t.id] = treeId;
              migratedTrees++;
            }
          }
        }

        final now = DateTime.now();
        for (final c in snapshot.comments) {
          final treeId = treeIdMap[c.treeId];
          final content = c.data.trim();
          if (treeId == null || content.isEmpty) continue;
          await _db
              .into(_db.comments)
              .insert(
                CommentsCompanion.insert(
                  treeId: treeId,
                  date: now,
                  content: content,
                  syncStatus: const Value(SyncStatus.pendingCreate),
                ),
              );
          migratedComments++;
        }
      });
    } catch (_) {
      for (final file in createdImages) {
        try {
          if (file.existsSync()) await file.delete();
        } on Object {
          // Best-effort cleanup of copied images on rollback.
        }
      }
      rethrow;
    }

    // 5. Remove `db.sqlite` so the user is not prompted again (`db.old` stays).
    await dbFile.delete();
    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = File('${dbFile.path}$suffix');
      if (sidecar.existsSync()) await sidecar.delete();
    }

    return LegacyMigrationReport(
      orchards: migratedOrchards,
      fruits: migratedFruits,
      lines: migratedLines,
      trees: migratedTrees,
      comments: migratedComments,
      imagesCopied: imagesCopied,
      imagesMissing: imagesMissing,
      backupPath: backupPath,
      externalBackupPath: externalBackupPath,
    );
  }

  static Set<String> _existingTables(sq.Database db) {
    final rows = db.select(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    return {for (final r in rows) r['name'] as String};
  }

  static int _countRows(sq.Database db, Set<String> tables, String table) {
    if (!tables.contains(table)) return 0;
    final rows = db.select('SELECT COUNT(*) AS c FROM $table');
    return (rows.first['c'] as num).toInt();
  }

  static _LegacySnapshot _readSnapshot(sq.Database db) {
    final tables = _existingTables(db);

    final fruits = <_LegacyFruit>[];
    if (tables.contains('fruits')) {
      for (final r in db.select('SELECT * FROM fruits')) {
        fruits.add(
          _LegacyFruit(
            id: (r['id'] as num).toInt(),
            name: (r['fruits'] as String?) ?? '',
            description: (r['description'] as String?) ?? '',
            timeRipe: (r['ripe'] as String?) ?? '',
            timePlant: (r['plant'] as String?) ?? '',
            type: (r['type'] as String?) ?? '',
            illustrationPath: r['illustration'] as String?,
          ),
        );
      }
    }

    final orchards = <_LegacyOrchard>[];
    if (tables.contains('orchard')) {
      for (final r in db.select('SELECT * FROM orchard')) {
        orchards.add(
          _LegacyOrchard(
            id: (r['id'] as num).toInt(),
            name: (r['name'] as String?) ?? '',
            location: (r['location'] as String?) ?? '',
            illustrationPath: r['illustration'] as String?,
            mapPath: r['map'] as String?,
          ),
        );
      }
    }

    final trees = <_LegacyTree>[];
    if (tables.contains('trees')) {
      for (final r in db.select('SELECT * FROM trees')) {
        trees.add(
          _LegacyTree(
            id: (r['id'] as num).toInt(),
            orchardId: (r['orchard_id'] as num).toInt(),
            fruitId: (r['fruit_id'] as num?)?.toInt(),
            name: (r['name'] as String?) ?? '',
            row: '${r['row'] ?? ''}',
            column: '${r['column'] ?? ''}',
            plantedAt: _parseLegacyDate(r['date']),
          ),
        );
      }
    }

    final comments = <_LegacyComment>[];
    if (tables.contains('comment')) {
      for (final r in db.select('SELECT * FROM comment')) {
        comments.add(
          _LegacyComment(
            id: (r['id'] as num).toInt(),
            treeId: (r['tree_id'] as num).toInt(),
            data: (r['data'] as String?) ?? '',
          ),
        );
      }
    }

    return _LegacySnapshot(
      fruits: fruits,
      orchards: orchards,
      trees: trees,
      comments: comments,
    );
  }

  static DateTime? _parseLegacyDate(Object? raw) {
    if (raw == null) return null;
    if (raw is int) {
      // Drift stores unix seconds by default; values > 1e11 are milliseconds.
      if (raw.abs() > 100000000000) {
        return DateTime.fromMillisecondsSinceEpoch(raw);
      }
      return DateTime.fromMillisecondsSinceEpoch(raw * 1000);
    }
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch((raw * 1000).round());
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return DateTime.tryParse(raw.trim());
    }
    return null;
  }

  static String _clampName(
    String raw, {
    required String fallback,
    int maxLen = 64,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return fallback;
    if (trimmed.length <= maxLen) return trimmed;
    return trimmed.substring(0, maxLen);
  }

  static String? _mergeDescription(String? base, List<String> additions) {
    final parts = <String>[
      if (base != null && base.trim().isNotEmpty) base.trim(),
      ...additions,
    ];
    if (parts.isEmpty) return null;
    return parts.join('\n\n');
  }

  // --- Mapping & parsing helpers (exposed for unit testing) ---

  /// Maps v1 tree/variety labels (e.g. `"Pommier"`) to v2 `kFruitTypes`
  /// (e.g. `"Pomme"`). Returns `(mappedType, fallbackNote)` when mapped to
  /// `'Autre'`.
  static (String?, String?) mapLegacyFruitType(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty || _stripAccents(trimmed.toLowerCase()) == 'sans variete') {
      return (null, null);
    }
    final normalized = _stripAccents(trimmed.toLowerCase());
    final mapped = _v1TypeToV2[normalized];
    if (mapped != null) return (mapped, null);

    for (final v2 in kFruitTypes) {
      if (_stripAccents(v2.toLowerCase()) == normalized) {
        return (v2, null);
      }
    }
    return ('Autre', 'Ancienne variété : $trimmed');
  }

  /// Parses free-text French periods like `"Avril - Mai"`, `"mars/avril"`,
  /// `"Septembre"`, `"11 - 1"` into a [MonthRange]. Returns `null` if the text
  /// cannot be cleanly mapped to months.
  static MonthRange? parseMonthRange(String? raw) {
    if (raw == null) return null;
    final cleaned = _stripAccents(raw.toLowerCase()).trim();
    if (cleaned.isEmpty) return null;

    // 1. Numeric format like "4", "4-5", "09 à 10".
    final numericOnly = RegExp(
      r'^\s*(\d{1,2})\s*(?:[-–—/]|a|au)?\s*(\d{1,2})?\s*$',
    ).firstMatch(cleaned);
    if (numericOnly != null) {
      final from = int.tryParse(numericOnly.group(1)!);
      final to = numericOnly.group(2) == null
          ? from
          : int.tryParse(numericOnly.group(2)!);
      if (from != null &&
          to != null &&
          from >= 1 &&
          from <= 12 &&
          to >= 1 &&
          to <= 12) {
        return MonthRange(from, to);
      }
    }

    // 2. Named French months (full or abbreviated).
    final tokens = cleaned
        .split(RegExp(r'[^a-z]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final months = <int>[];
    for (final token in tokens) {
      final month = _monthLookup[token];
      if (month != null) months.add(month);
    }
    if (months.isEmpty) return null;
    return MonthRange(months.first, months.last);
  }

  /// Natural comparison for legacy `row` / `column` values (`"2"` < `"2a"` < `"10"`).
  static int compareLegacyRows(String a, String b) {
    final ma = RegExp(r'^(\d+)(.*)$').firstMatch(a.trim());
    final mb = RegExp(r'^(\d+)(.*)$').firstMatch(b.trim());
    if (ma != null && mb != null) {
      final na = int.parse(ma.group(1)!);
      final nb = int.parse(mb.group(1)!);
      if (na != nb) return na.compareTo(nb);
      return ma.group(2)!.compareTo(mb.group(2)!);
    }
    return a.compareTo(b);
  }

  static String _stripAccents(String input) {
    const replacements = {
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'î': 'i',
      'ï': 'i',
      'ô': 'o',
      'ö': 'o',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
      'œ': 'oe',
    };
    final buf = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      buf.write(replacements[ch] ?? ch);
    }
    return buf.toString();
  }

  static const _v1TypeToV2 = <String, String>{
    'abricotier': 'Abricot',
    'amandier': 'Amande',
    'cassis': 'Cassis',
    'cassissier': 'Cassis',
    'cerisier': 'Cerise',
    'chataignier': 'Châtaigne',
    'cognassier': 'Coing',
    'figuier': 'Figue',
    'framboisier': 'Framboise',
    'grenadier': 'Grenade',
    'groseille': 'Groseille',
    'groseiller': 'Groseille',
    'groseillier': 'Groseille',
    'kiwi': 'Kiwi',
    'mure': 'Mûre',
    'murier': 'Mûre',
    'myrtille': 'Myrtille',
    'myrtillier': 'Myrtille',
    'nectarine': 'Nectarine',
    'nectarinier': 'Nectarine',
    'neflier': 'Nèfle',
    'noisetier': 'Noisette',
    'noyer': 'Noix',
    'olivier': 'Olive',
    'pecher': 'Pêche',
    'plaqueminier': 'Kaki',
    'poirier': 'Poire',
    'pommier': 'Pomme',
    'prunier': 'Prune',
    'vigne': 'Raisin',
  };

  static const _monthLookup = <String, int>{
    'janvier': 1,
    'janv': 1,
    'jan': 1,
    'fevrier': 2,
    'fevr': 2,
    'fev': 2,
    'mars': 3,
    'mar': 3,
    'avril': 4,
    'avr': 4,
    'mai': 5,
    'juin': 6,
    'juillet': 7,
    'juil': 7,
    'aout': 8,
    'septembre': 9,
    'sept': 9,
    'sep': 9,
    'octobre': 10,
    'oct': 10,
    'novembre': 11,
    'nov': 11,
    'decembre': 12,
    'dec': 12,
  };
}

class _LegacySnapshot {
  final List<_LegacyFruit> fruits;
  final List<_LegacyOrchard> orchards;
  final List<_LegacyTree> trees;
  final List<_LegacyComment> comments;

  const _LegacySnapshot({
    required this.fruits,
    required this.orchards,
    required this.trees,
    required this.comments,
  });
}

class _LegacyFruit {
  final int id;
  final String name;
  final String description;
  final String timeRipe;
  final String timePlant;
  final String type;
  final String? illustrationPath;

  const _LegacyFruit({
    required this.id,
    required this.name,
    required this.description,
    required this.timeRipe,
    required this.timePlant,
    required this.type,
    required this.illustrationPath,
  });
}

class _LegacyOrchard {
  final int id;
  final String name;
  final String location;
  final String? illustrationPath;
  final String? mapPath;

  const _LegacyOrchard({
    required this.id,
    required this.name,
    required this.location,
    required this.illustrationPath,
    required this.mapPath,
  });
}

class _LegacyTree {
  final int id;
  final int orchardId;
  final int? fruitId;
  final String name;
  final String row;
  final String column;
  final DateTime? plantedAt;

  const _LegacyTree({
    required this.id,
    required this.orchardId,
    required this.fruitId,
    required this.name,
    required this.row,
    required this.column,
    required this.plantedAt,
  });
}

class _LegacyComment {
  final int id;
  final int treeId;
  final String data;

  const _LegacyComment({
    required this.id,
    required this.treeId,
    required this.data,
  });
}
