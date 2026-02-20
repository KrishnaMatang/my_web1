import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'my_app.db');
    return await openDatabase(
      path,
      version: 5,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, email TEXT, mobile TEXT, password TEXT, address TEXT, size TEXT, formal INTEGER, casual INTEGER, streetwear INTEGER)''');
        await db.execute('''CREATE TABLE wishlist(id INTEGER PRIMARY KEY AUTOINCREMENT, productName TEXT, price REAL, image TEXT)''');
        await db.execute('''CREATE TABLE cart(id INTEGER PRIMARY KEY AUTOINCREMENT, productName TEXT, price REAL, image TEXT, quantity INTEGER)''');
        await db.execute('''CREATE TABLE orders(id INTEGER PRIMARY KEY AUTOINCREMENT, productName TEXT, price REAL, image TEXT, quantity INTEGER, date TEXT, status TEXT)''');
        await db.execute('''CREATE TABLE shipping_address(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, phone TEXT, pincode TEXT, city TEXT, address TEXT)''');
        await db.execute('''CREATE TABLE payment(id INTEGER PRIMARY KEY AUTOINCREMENT, method TEXT, cardNumber TEXT, expiry TEXT, cvv TEXT, date TEXT)''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 5) {
          await db.execute("DROP TABLE IF EXISTS orders");
          await db.execute('''CREATE TABLE orders(id INTEGER PRIMARY KEY AUTOINCREMENT, productName TEXT, price REAL, image TEXT, quantity INTEGER, date TEXT, status TEXT)''');
        }
      },
    );
  }

  /// ===== USER METHODS =====
  Future<void> saveUser(Map<String, dynamic> user) async {
    final db = await database;
    await db.insert('users', user);
  }

  Future<void> saveUserPreferences(Map<String, dynamic> prefs) async {
    final db = await database;

    await db.update(
      'users',
      prefs,
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await database;
    final res = await db.query('users', where: 'email = ? AND password = ?', whereArgs: [email, password]);
    return res.isNotEmpty ? res.first : null;
  }

  Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final res = await db.query('users');
    return res.isNotEmpty ? res.first : null;
  }

  Future<void> logoutUser() async {
    final db = await database;
    await db.delete('users');
  }

  /// ===== WISHLIST METHODS =====
  Future<List<Map<String, dynamic>>> getWishlist() async {
    final db = await database;
    return await db.query('wishlist');
  }

  Future<void> addToWishlist(Map<String, dynamic> item) async {
    final db = await database;
    final existing = await db.query('wishlist', where: 'productName = ?', whereArgs: [item['productName']]);
    if (existing.isEmpty) {
      await db.insert('wishlist', item);
    }
  }

  Future<void> removeFromWishlist(String productName) async {
    final db = await database;
    await db.delete('wishlist', where: 'productName = ?', whereArgs: [productName]);
  }

  /// ===== CART METHODS =====
  Future<List<Map<String, dynamic>>> getCart() async {
    final db = await database;
    return await db.query('cart');
  }

  Future<void> addToCart(Map<String, dynamic> product) async {
    final db = await database;
    final existing = await db.query('cart', where: 'productName = ?', whereArgs: [product['productName']]);

    if (existing.isNotEmpty) {
      int currentQty = (existing.first['quantity'] as int? ?? 1);
      await db.update(
        'cart',
        {'quantity': currentQty + 1},
        where: 'productName = ?',
        whereArgs: [product['productName']],
      );
    } else {
      Map<String, dynamic> newProduct = Map.from(product);
      newProduct['quantity'] = 1;
      await db.insert('cart', newProduct);
    }
  }

  Future<void> removeFromCart(String productName) async {
    final db = await database;
    await db.delete('cart', where: 'productName = ?', whereArgs: [productName]);
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart');
  }

  /// ===== ORDERS METHODS =====
  Future<void> addOrder(Map<String, dynamic> order) async {
    final db = await database;
    await db.insert('orders', order);
  }

  Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await database;
    return await db.query('orders', orderBy: 'id DESC');
  }

  /// ===== SHIPPING ADDRESS METHODS =====
  Future<void> saveShippingAddress(Map<String, dynamic> address) async {
    final db = await database;
    await db.insert('shipping_address', address);
  }

  /// ===== PAYMENT METHODS =====
  Future<void> addPayment(Map<String, dynamic> payment) async {
    final db = await database;
    await db.insert('payment', payment);
  }
}