import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../../core/constants/api_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(ApiConstants.databaseName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: ApiConstants.databaseVersion,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Create currencies table
    await db.execute('''
      CREATE TABLE ${ApiConstants.currenciesTable} (
        id TEXT PRIMARY KEY,
        currencyName TEXT NOT NULL,
        currencySymbol TEXT NOT NULL,
        countryCode TEXT NOT NULL
      )
    ''');

    // Create historical_data table
    await db.execute('''
      CREATE TABLE ${ApiConstants.historicalDataTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        currencyPair TEXT NOT NULL,
        date TEXT NOT NULL,
        rate REAL NOT NULL,
        UNIQUE(currencyPair, date)
      )
    ''');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

