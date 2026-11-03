import 'package:drift/drift.dart';
import 'package:verger/core/password_hasher.dart';
import 'package:verger/data/db/app_database.dart';

/// Fills an empty database with demo data (debug builds only).
///
/// Login: `demo` / `demo1234`.
class MockSeed {
  static const demoUsername = 'demo';
  static const demoPassword = 'demo1234';

  static Future<void> runIfEmpty(
    AppDatabase db, {
    PasswordHasher hasher = const PasswordHasher(),
  }) async {
    if (await db.usersDao.hasAnyUser()) return;

    final hashed = await hasher.hash(demoPassword);

    await db.transaction(() async {
      final user = await db.usersDao.insertUser(
        UsersCompanion.insert(
          username: demoUsername,
          email: 'demo@verger.app',
          authProvider: AuthProvider.password,
          passwordHash: Value(hashed.hash),
          passwordSalt: Value(hashed.salt),
        ),
      );

      final fruits = <String, Fruit>{};
      for (final (name, type, description, flowering, harvest) in [
        ('Pomme Golden', 'Pomme', 'Pommier', (4, 5), (9, 10)),
        ('Poire Williams', 'Poire', 'Poirier', (4, 4), (8, 9)),
        ('Cerise Burlat', 'Cerise', 'Cerisier', (3, 4), (5, 6)),
        ('Prune Reine-Claude', 'Prune', 'Prunier', (4, 4), (8, 9)),
        ('Abricot Bergeron', 'Abricot', 'Abricotier', (3, 3), (7, 8)),
        ('Pêche de vigne', 'Pêche', 'Pêcher', (3, 4), (9, 9)),
      ]) {
        fruits[description] = await db.fruitsDao.insertFruit(
          FruitsCompanion.insert(
            userId: user.id,
            name: name,
            description: Value(description),
            type: Value(type),
            floweringFrom: Value(flowering.$1),
            floweringTo: Value(flowering.$2),
            harvestFrom: Value(harvest.$1),
            harvestTo: Value(harvest.$2),
          ),
        );
      }

      final orchards = db.orchardsDao;
      for (final (name, place, lineCodes) in [
        ('Verger du Moulin', 'Saint-Émilion, Gironde', ['A', 'B', 'C']),
        ('Le Clos des Pommiers', 'Lisieux, Calvados', ['A', 'B']),
        ('Jardin familial', 'Rennes, Ille-et-Vilaine', <String>[]),
      ]) {
        final orchard = await orchards.insertOrchard(
          OrchardsCompanion.insert(userId: user.id, name: name, place: place),
        );
        for (final code in lineCodes) {
          final line = await orchards.insertLine(
            LinesCompanion.insert(orchardId: orchard.id, code: code),
          );
          final types = fruits.values.toList();
          for (var position = 1; position <= 4; position++) {
            final fruit = types[(position + code.codeUnitAt(0)) % types.length];
            final tree = await orchards.insertTree(
              TreesCompanion.insert(
                lineId: line.id,
                fruitId: Value(fruit.id),
                name: '${fruit.description} $code$position',
                position: position,
                plantedAt: Value(DateTime(2019 + position, 11, 15)),
              ),
            );
            if (position == 1) {
              await orchards.insertComment(
                CommentsCompanion.insert(
                  treeId: tree.id,
                  date: DateTime.now().subtract(const Duration(days: 12)),
                  content: 'Taille effectuée, bonne reprise.',
                ),
              );
            }
          }
        }
      }

      final now = DateTime.now();
      for (final (i, title, content) in [
        (1, 'Taille', 'Tailler les pommiers de la ligne A avant mars.'),
        (3, 'Traitement', 'Bouillie bordelaise sur les pêchers.'),
        (5, 'Récolte', 'Cerises Burlat presque mûres, prévoir des paniers.'),
        (8, 'Arrosage', 'Installer le goutte-à-goutte sur les jeunes arbres.'),
        (13, 'Commande', 'Commander 3 porte-greffes M106.'),
        (21, 'Idée', 'Planter une haie de petits fruits au nord du verger.'),
      ]) {
        await db.notesDao.insertNote(
          NotesCompanion.insert(
            userId: user.id,
            date: now.subtract(Duration(days: i)),
            title: title,
            content: content,
          ),
        );
      }
    });
  }
}
