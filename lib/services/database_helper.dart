import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {

  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {

    if (_database != null) return _database!;

    _database = await _initDB('notes.db');

    return _database!;

  }

  Future<Database> _initDB(String filePath) async {

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );

  }

  Future _createDB(Database db, int version) async {

    await db.execute('''
    CREATE TABLE notes(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT,
      content TEXT,
      created_at TEXT,
      deadline TEXT
    )
    ''');

    await db.execute('''
    CREATE TABLE tags(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT
    )
    ''');

    await db.execute('''
    CREATE TABLE note_tags(
      note_id INTEGER,
      tag_id INTEGER
    )
    ''');

  }

  // ---------------- NOTES ----------------

  Future<int> insertNote(Map<String, dynamic> data) async {

    final db = await instance.database;

    return await db.insert(
      'notes',
      data,
    );

  }

  Future<List<Map<String, dynamic>>> getNotes() async {

    final db = await instance.database;

    return await db.query(
      'notes',
      orderBy: 'created_at DESC',
    );

  }

  Future<int> updateNote(int id, Map<String, dynamic> data) async {

    final db = await instance.database;

    return await db.update(
      'notes',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );

  }

  Future<int> deleteNote(int id) async {

    final db = await instance.database;

    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );

  }

  // ---------------- TAGS ----------------

  Future<int> insertTag(Map<String, dynamic> data) async {

    final db = await instance.database;

    return await db.insert(
      'tags',
      data,
    );

  }

  Future<List<Map<String, dynamic>>> getTags() async {

    final db = await instance.database;

    return await db.query(
      'tags',
      orderBy: 'name ASC',
    );

  }

  Future<void> addTagToNote(int noteId, int tagId) async {

    final db = await instance.database;

    await db.insert(
      'note_tags',
      {
        'note_id': noteId,
        'tag_id': tagId
      },
    );

  }
  Future<List<Map<String, dynamic>>> getTagsByNote(int noteId) async {

  final db = await instance.database;

  return await db.rawQuery('''
    SELECT tags.id, tags.name
    FROM tags
    INNER JOIN note_tags
    ON tags.id = note_tags.tag_id
    WHERE note_tags.note_id = ?
  ''', [noteId]);

}

}