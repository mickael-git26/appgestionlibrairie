import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    String path = join(dbPath, 'librairie.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE livres (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titre TEXT,
            auteur TEXT,
            categorie_id INTEGER,
            FOREIGN KEY(categorie_id) REFERENCES categories(id)
          )
        ''');
      },
    );
  }

  // ====== CRUD Catégories ======
  Future<int> insertCategorie(String nom) async {
    final dbClient = await db;
    return await dbClient.insert('categories', {'nom': nom});
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final dbClient = await db;
    return await dbClient.query('categories');
  }

  Future<int> updateCategorie(int id, String nom) async {
    final dbClient = await db;
    return await dbClient.update('categories', {'nom': nom}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCategorie(int id) async {
    final dbClient = await db;
    return await dbClient.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ====== CRUD Livres ======
  Future<int> insertLivre(String titre, String auteur, int categorieId) async {
    final dbClient = await db;
    return await dbClient.insert('livres', {
      'titre': titre,
      'auteur': auteur,
      'categorie_id': categorieId
    });
  }

  Future<List<Map<String, dynamic>>> getLivres(int categorieId) async {
    final dbClient = await db;
    return await dbClient.query('livres', where: 'categorie_id = ?', whereArgs: [categorieId]);
  }

  Future<int> updateLivre(int id, String titre, String auteur) async {
    final dbClient = await db;
    return await dbClient.update('livres', {'titre': titre, 'auteur': auteur}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteLivre(int id) async {
    final dbClient = await db;
    return await dbClient.delete('livres', where: 'id = ?', whereArgs: [id]);
  }
}
