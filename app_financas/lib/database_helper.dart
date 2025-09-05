import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Instância única da classe DatabaseHelper (Singleton)
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Construtor privado para inicializar o Singleton
  DatabaseHelper._init();

  // Obtém o banco de dados, criando caso não exista
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('financas.db'); // Nome do banco de dados
    return _database!;
  }

  // Inicializa o banco de dados SQLite
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath(); // Obtém o diretório do banco
    final path = join(dbPath, filePath); // Junta caminho ao nome do arquivo
    return await openDatabase(path, version: 2, onCreate: _createDB, onUpgrade: _upgradeDB); // Atualiza banco
  }

  // Método para criar tabelas do banco de dados
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        debt REAL NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        cost REAL NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (client_id) REFERENCES clients (id)
      );
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        description TEXT NOT NULL,
        value REAL NOT NULL,
        type TEXT NOT NULL,
        date TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE debt_changes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL,
        change_amount REAL NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (client_id) REFERENCES clients (id)
      );
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT UNIQUE NOT NULL,
        value TEXT NOT NULL
      );
    ''');
  }

  // Método para atualizar banco se necessário
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS settings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          key TEXT UNIQUE NOT NULL,
          value TEXT NOT NULL
        );
      ''');
    }
  }

  // ======================= CONFIGURAÇÕES (Audiodescrição) =======================

  // Salva ou atualiza uma configuração
  Future<void> updateConfig(String key, dynamic value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Obtém uma configuração do banco
  Future<String?> getConfig(String key) async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return result.isNotEmpty ? result.first['value'] as String : null;
  }

  // ======================= CLIENTES =======================

  Future<List<Map<String, dynamic>>> fetchClients() async {
    final db = await database;
    return await db.query('clients');
  }

  Future<void> insertClient(Map<String, dynamic> client) async {
    final db = await database;
    await db.insert('clients', client);
  }

  Future<void> updateClient(int id, Map<String, dynamic> client) async {
    final db = await database;
    await db.update('clients', client, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteClient(int id) async {
    final db = await database;
    await db.delete('clients', where: 'id = ?', whereArgs: [id]);
  }

  // ======================= PRODUTOS =======================

  Future<List<Map<String, dynamic>>> fetchProducts() async {
    final db = await database;
    return await db.query('products');
  }

  Future<void> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    await db.insert('products', product);
  }

  Future<void> updateProduct(int id, Map<String, dynamic> product) async {
    final db = await database;
    await db.update('products', product, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteProduct(int id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ======================= PAGAMENTOS =======================

  Future<List<Map<String, dynamic>>> fetchPayments() async {
    final db = await database;
    return await db.query('payments');
  }

  Future<List<Map<String, dynamic>>> fetchPaymentsByClient(int clientId) async {
    final db = await database;
    return await db.query('payments', where: 'client_id = ?', whereArgs: [clientId]);
  }

  Future<List<Map<String, dynamic>>> fetchPaymentsBetweenDates(String startDate, String endDate) async {
    final db = await database;
    return await db.query(
      'payments',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date ASC',
    );
  }

  Future<void> insertPayment(Map<String, dynamic> payment) async {
    final db = await database;
    await db.insert('payments', payment);
  }

  Future<void> deletePayment(int id) async {
    final db = await database;
    await db.delete('payments', where: 'id = ?', whereArgs: [id]);
  }

  // ======================= TRANSAÇÕES =======================

  Future<List<Map<String, dynamic>>> fetchTransactions() async {
    final db = await database;
    return await db.query('transactions');
  }

  Future<List<Map<String, dynamic>>> fetchTransactionsBetweenDates(String startDate, String endDate) async {
    final db = await database;
    return await db.query(
      'transactions',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date ASC',
    );
  }

  Future<void> insertTransaction(Map<String, dynamic> transaction) async {
    final db = await database;
    await db.insert('transactions', transaction);
  }

  // ======================= DÍVIDAS =======================

  Future<void> insertDebtChange(Map<String, dynamic> debtChange) async {
    final db = await database;
    await db.insert('debt_changes', debtChange);
  }

  Future<List<Map<String, dynamic>>> fetchDebtChanges(int clientId) async {
    final db = await database;
    return await db.query('debt_changes', where: 'client_id = ?', whereArgs: [clientId]);
  }
}