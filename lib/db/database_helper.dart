import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/mobile_number_model.dart';
import '../models/recharge_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('next_recharge.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const boolType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE mobile_numbers (
  id $idType,
  name $textType,
  number $textType,
  operator $textType,
  is_family $boolType,
  relationship $textType
)
''');

    await db.execute('''
CREATE TABLE recharge_history (
  id $idType,
  mobile_id $integerType,
  amount $realType,
  plan_name $textType,
  validity_days $integerType,
  recharge_date $textType,
  expiry_date $textType,
  FOREIGN KEY (mobile_id) REFERENCES mobile_numbers (id) ON DELETE CASCADE
)
''');
  }

  // Mobile Number Operations
  Future<MobileNumberModel> createMobileNumber(
    MobileNumberModel mobileNumber,
  ) async {
    final db = await instance.database;
    final id = await db.insert('mobile_numbers', mobileNumber.toMap());
    mobileNumber.id = id;
    return mobileNumber;
  }

  Future<MobileNumberModel> readMobileNumber(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'mobile_numbers',
      columns: [
        'id',
        'name',
        'number',
        'operator',
        'is_family',
        'relationship',
      ],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return MobileNumberModel.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<MobileNumberModel>> readAllMobileNumbers() async {
    final db = await instance.database;
    final result = await db.query('mobile_numbers');
    return result.map((json) => MobileNumberModel.fromMap(json)).toList();
  }

  Future<int> updateMobileNumber(MobileNumberModel mobileNumber) async {
    final db = await instance.database;
    return db.update(
      'mobile_numbers',
      mobileNumber.toMap(),
      where: 'id = ?',
      whereArgs: [mobileNumber.id],
    );
  }

  Future<int> deleteMobileNumber(int id) async {
    final db = await instance.database;
    return await db.delete('mobile_numbers', where: 'id = ?', whereArgs: [id]);
  }

  // Recharge Operations
  Future<RechargeModel> createRecharge(RechargeModel recharge) async {
    final db = await instance.database;
    final id = await db.insert('recharge_history', recharge.toMap());
    recharge.id = id;
    return recharge;
  }

  Future<List<RechargeModel>> readRechargesForMobile(int mobileId) async {
    final db = await instance.database;
    final result = await db.query(
      'recharge_history',
      where: 'mobile_id = ?',
      whereArgs: [mobileId],
      orderBy: 'recharge_date DESC',
    );
    return result.map((json) => RechargeModel.fromMap(json)).toList();
  }

  Future<RechargeModel?> getLatestRecharge(int mobileId) async {
    final db = await instance.database;
    final result = await db.query(
      'recharge_history',
      where: 'mobile_id = ?',
      whereArgs: [mobileId],
      orderBy: 'recharge_date DESC',
      limit: 1,
    );
    if (result.isNotEmpty) {
      return RechargeModel.fromMap(result.first);
    }
    return null;
  }

  Future<List<RechargeModel>> readAllRecharges() async {
    final db = await instance.database;
    final result = await db.query('recharge_history');
    return result.map((json) => RechargeModel.fromMap(json)).toList();
  }

  Future<int> updateRecharge(RechargeModel recharge) async {
    final db = await instance.database;
    return db.update(
      'recharge_history',
      recharge.toMap(),
      where: 'id = ?',
      whereArgs: [recharge.id],
    );
  }

  Future<int> deleteRecharge(int id) async {
    final db = await instance.database;
    return await db.delete(
      'recharge_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

   Future<int> deleteAllRecharge(int mobileId) async {
    final db = await instance.database;
    return await db.delete(
      'recharge_history',
      where: 'mobile_id = ?',
      whereArgs: [mobileId],
    );
  }

  Future<Map<String, double>> getMonthlyExpenses() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT strftime('%Y-%m', recharge_date) as month, SUM(amount) as total
      FROM recharge_history
      GROUP BY month
      ORDER BY month DESC
      LIMIT 12
    ''');

    final Map<String, double> monthlyExpenses = {};
    for (var row in result) {
      monthlyExpenses[row['month'] as String] = (row['total'] as num)
          .toDouble();
    }
    return monthlyExpenses;
  }
}
