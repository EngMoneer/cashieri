import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // تصميم (Singleton) لضمان وجود نسخة واحدة فقط من قاعدة البيانات تعمل في التطبيق
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // دالة للاتصال بقاعدة البيانات (تفتحها إذا كانت موجودة، أو تنشئها إذا كانت أول مرة)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cashier.db');
    return _database!;
  }

  // دالة إنشاء ملف قاعدة البيانات داخل ذاكرة الهاتف
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // هنا يتم بناء الجداول (الرفوف داخل الخزنة) لأول مرة
  // دالة بناء الجداول داخل الخزنة
  Future _createDB(Database db, int version) async {
    // 1. جدول المخزن
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        buyPrice REAL NOT NULL,
        sellPrice REAL NOT NULL,
        stock INTEGER NOT NULL,
        imagePath TEXT
      )
    ''');

    // 2. جدول العملاء الرسميين
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL
      )
    ''');

    // 3. جدول المبيعات (المحدث: أضفنا totalCost)
    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productsSummary TEXT NOT NULL,
        totalAmount REAL NOT NULL,
        totalCost REAL NOT NULL, -- 🆕 عمود تكلفة البضاعة (رأس المال)
        amountPaid REAL NOT NULL,
        remainingAmount REAL NOT NULL,
        paymentType TEXT NOT NULL,
        customerName TEXT,
        customerId INTEGER,
        date TEXT NOT NULL,
        lastPaymentDate TEXT 
      )
    ''');

    // 4. 🆕 جدول المصروفات الجديد
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // دالة لإغلاق قاعدة البيانات (تستخدم عند إغلاق التطبيق تماماً)
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}