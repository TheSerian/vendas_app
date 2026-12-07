import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _databaseName = 'vendas_app.db';
  static const _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE clients (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        image_url TEXT NOT NULL,
        category TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        client_id TEXT NOT NULL,
        client_name TEXT NOT NULL,
        client_email TEXT NOT NULL,
        client_phone TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        product_name TEXT NOT NULL,
        product_price REAL NOT NULL,
        product_image_url TEXT NOT NULL,
        product_category TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    const uuid = Uuid();
    final batch = db.batch();

    for (final name in ['Informática', 'Móveis', 'Geral']) {
      batch.insert('categories', {'id': uuid.v4(), 'name': name});
    }

    batch.insert('clients', {
      'id': uuid.v4(),
      'name': 'João Silva',
      'email': 'joao.silva@example.com',
      'phone': '11999999999',
    });
    batch.insert('clients', {
      'id': uuid.v4(),
      'name': 'Maria Souza',
      'email': 'maria.souza@example.com',
      'phone': '21988888888',
    });

    final initialProducts = [
      {
        'name': 'Notebook',
        'price': 2500.0,
        'image_url': 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?q=80&w=600&auto=format&fit=crop',
        'category': 'Informática',
      },
      {
        'name': 'Cadeira',
        'price': 80.0,
        'image_url': 'https://images.unsplash.com/photo-1505843490538-5133c6c7d0e1?q=80&w=600&auto=format&fit=crop',
        'category': 'Móveis',
      },
      {
        'name': 'Teclado Mecânico',
        'price': 150.0,
        'image_url': 'https://images.unsplash.com/photo-1595225476474-87563907a212?q=80&w=600&auto=format&fit=crop',
        'category': 'Informática',
      },
      {
        'name': 'Monitor 24" Full HD',
        'price': 500.0,
        'image_url': 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?q=80&w=600&auto=format&fit=crop',
        'category': 'Informática',
      },
      {
        'name': 'Mouse Sem Fio',
        'price': 50.0,
        'image_url': 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?q=80&w=600&auto=format&fit=crop',
        'category': 'Informática',
      },
    ];

    for (final p in initialProducts) {
      batch.insert('products', {
        'id': uuid.v4(),
        'name': p['name'],
        'price': p['price'],
        'image_url': p['image_url'],
        'category': p['category'],
        'is_favorite': 0,
      });
    }

    await batch.commit(noResult: true);
  }
}