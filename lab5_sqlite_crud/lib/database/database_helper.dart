import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/note_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  static const String _dbName = 'lab5_notes.db';
  static const int _dbVersion = 1;
  static const String _tableName = 'notes';

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(_dbName);
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final String dbPath = await getDatabasesPath();
    final String fullPath = p.join(dbPath, fileName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // CREATE: Thêm ghi chú mới
  Future<int> insertNote(NoteModel note) async {
    final Database db = await database;
    return db.insert(
      _tableName,
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ: Lấy toàn bộ ghi chú (mới nhất lên đầu)
  Future<List<NoteModel>> getAllNotes() async {
    final Database db = await database;
    final rows = await db.query(
      _tableName,
      orderBy: 'id DESC',
    );
    return rows.map((row) => NoteModel.fromMap(row)).toList();
  }

  // READ (Search): Tìm kiếm theo tiêu đề hoặc nội dung
  Future<List<NoteModel>> searchNotes(String keyword) async {
    final Database db = await database;
    final String pattern = '%$keyword%';
    final rows = await db.query(
      _tableName,
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: [pattern, pattern],
      orderBy: 'id DESC',
    );
    return rows.map((row) => NoteModel.fromMap(row)).toList();
  }

  // UPDATE: Cập nhật ghi chú theo id
  Future<int> updateNote(NoteModel note) async {
    if (note.id == null) return 0;
    final Database db = await database;
    return db.update(
      _tableName,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // DELETE: Xóa ghi chú theo id
  Future<int> deleteNote(int id) async {
    final Database db = await database;
    return db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final Database? db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}