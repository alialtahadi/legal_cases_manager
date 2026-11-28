import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/case_model.dart';
import '../models/law_document_model.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'legal_cases_manager.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cases (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            caseNumber TEXT NOT NULL,
            caseYear TEXT NOT NULL,
            plaintiff TEXT NOT NULL,
            defendant TEXT NOT NULL,
            hearingDate TEXT NOT NULL,
            decision TEXT NOT NULL,
            decisionParty TEXT NOT NULL,
            nextHearingDate TEXT,
            courtName TEXT NOT NULL,
            totalFees REAL DEFAULT 0,
            feesArrangement TEXT DEFAULT '',
            paidAmount REAL DEFAULT 0,
            decisionExecuted INTEGER DEFAULT 0,
            executionNotes TEXT DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE law_documents (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            filePath TEXT NOT NULL,
            extractedText TEXT NOT NULL,
            addedAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertCase(CaseModel item) async {
    final db = await database;
    return await db.insert('cases', item.toMap());
  }

  Future<List<CaseModel>> getCases({bool onlyConcernedUs = false}) async {
    final db = await database;
    final rows = onlyConcernedUs
        ? await db.query(
            'cases',
            where: 'decisionParty = ?',
            whereArgs: ['نحن'],
            orderBy: 'hearingDate DESC',
          )
        : await db.query('cases', orderBy: 'hearingDate DESC');
    return rows.map((e) => CaseModel.fromMap(e)).toList();
  }

  Future<int> updateCase(CaseModel item) async {
    final db = await database;
    return await db.update(
      'cases',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteCase(int id) async {
    final db = await database;
    return await db.delete('cases', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertLawDocument(LawDocumentModel doc) async {
    final db = await database;
    return await db.insert('law_documents', doc.toMap());
  }

  Future<List<LawDocumentModel>> getLawDocuments() async {
    final db = await database;
    final rows = await db.query('law_documents', orderBy: 'addedAt DESC');
    return rows.map((e) => LawDocumentModel.fromMap(e)).toList();
  }

  Future<int> deleteLawDocument(int id) async {
    final db = await database;
    return await db.delete('law_documents', where: 'id = ?', whereArgs: [id]);
  }
}
