import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/furniture_model.dart';
import '../models/cart_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  static const String adminUser = "admin";
  static const String adminPass = "admin123";

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('furniture_modern.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    return await openDatabase(
      join(dbPath, filePath),
      // NAIKKAN VERSION menjadi 2 agar tabel di-reset dengan kolom userId yang baru
      version: 2, 
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // Fungsi untuk menangani update database tanpa hapus manual
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS cart');
      await _createDB(db, newVersion);
    }
  }

  Future _createDB(Database db, int version) async {
    // Tabel Produk
    await db.execute('''CREATE TABLE furniture (
      id INTEGER PRIMARY KEY AUTOINCREMENT, 
      nama TEXT, 
      harga REAL, 
      deskripsi TEXT, 
      kategori TEXT, 
      stok INTEGER, 
      material TEXT, 
      imagePath TEXT
    )''');

    // Tabel Users
    await db.execute('''CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT, 
      username TEXT UNIQUE, 
      password TEXT, 
      role TEXT
    )''');

    // TABEL KERANJANG (Sudah ditambah kolom userId)
    await db.execute('''CREATE TABLE cart (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      userId TEXT,        -- KOLOM INI WAJIB ADA
      productId INTEGER,
      nama TEXT,
      harga REAL,
      imagePath TEXT,
      quantity INTEGER
    )''');
  }

  // --- AUTH FUNCTIONS ---
  Future<int> register(String u, String p, String r) async => 
      (await database).insert('users', {'username': u, 'password': p, 'role': r});

  Future<Map<String, dynamic>?> login(String u, String p) async {
    if (u == adminUser && p == adminPass) return {'username': adminUser, 'role': 'admin'};
    final res = await (await database).query('users', where: 'username = ? AND password = ?', whereArgs: [u, p]);
    return res.isNotEmpty ? res.first : null;
  }

  // --- FURNITURE CRUD ---
  Future<int> create(Furniture f) async => (await database).insert('furniture', f.toMap());
  
  Future<List<Furniture>> readAll() async {
    final res = await (await database).query('furniture');
    return res.map((e) => Furniture.fromMap(e)).toList();
  }
  
  Future<int> update(Furniture f) async => (await database).update('furniture', f.toMap(), where: 'id = ?', whereArgs: [f.id]);
  
  Future<int> delete(int id) async => (await database).delete('furniture', where: 'id = ?', whereArgs: [id]);

  // --- CART FUNCTIONS (Disesuaikan dengan userId) ---
  
  Future<int> addToCart(CartItem item) async {
    final db = await instance.database;
    
    // Cek apakah produk yang sama sudah ada di keranjang MILIK USER TERSEBUT
    final res = await db.query(
      'cart', 
      where: 'productId = ? AND userId = ?', 
      whereArgs: [item.productId, item.userId]
    );

    if (res.isNotEmpty) {
      // Jika ada, tambahkan quantity yang baru ke yang lama
      int oldQty = res.first['quantity'] as int;
      int newQty = oldQty + item.quantity; 
      
      return await db.update(
        'cart', 
        {'quantity': newQty}, 
        where: 'productId = ? AND userId = ?', 
        whereArgs: [item.productId, item.userId]
      );
    } else {
      return await db.insert('cart', item.toMap());
    }
  }

  Future<List<CartItem>> getCartItems(String userId) async {
    final db = await instance.database;
    final result = await db.query(
      'cart', 
      where: 'userId = ?', 
      whereArgs: [userId]
    );

    return result.map((json) => CartItem(
      id: json['id'] as int?,
      userId: json['userId'] as String,
      productId: json['productId'] as int,
      nama: json['nama'] as String,
      harga: (json['harga'] as num).toDouble(),
      imagePath: json['imagePath'] as String,
      quantity: json['quantity'] as int,
    )).toList();
  }

  Future<int> deleteCartItem(int id) async {
    final db = await instance.database;
    return await db.delete('cart', where: 'id = ?', whereArgs: [id]);
  }

Future<void> clearCart(String userId) async {
  final db = await instance.database;
  await db.delete('cart', where: 'userId = ?', whereArgs: [userId]);
}

Future<bool> checkout(List<CartItem> cartItems) async {
  final db = await instance.database;

  try {
    // Mulai transaksi database
    await db.transaction((txn) async {
      for (var item in cartItems) {
        // 1. Ambil stok produk saat ini dari tabel furniture
        final List<Map<String, dynamic>> res = await txn.query(
          'furniture',
          columns: ['stok'],
          where: 'id = ?',
          whereArgs: [item.productId],
        );

        if (res.isNotEmpty) {
          int currentStock = res.first['stok'] as int;
          int newStock = currentStock - item.quantity;

          if (newStock < 0) {
            throw Exception("Stok untuk ${item.nama} tidak mencukupi!");
          }

          // 2. Update stok baru ke tabel furniture
          await txn.update(
            'furniture',
            {'stok': newStock},
            where: 'id = ?',
            whereArgs: [item.productId],
          );
        }
      }

      // 3. Hapus semua item di keranjang milik user setelah stok berhasil dikurangi
      // Pastikan Anda mengirim userId jika ingin menghapus keranjang spesifik user
      await txn.delete('cart', where: 'userId = ?', whereArgs: [cartItems.first.userId]);
    });
    return true; // Berhasil
  } catch (e) {
    print("Checkout Error: $e");
    return false; // Gagal
  }
}
}