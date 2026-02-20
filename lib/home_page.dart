/*import 'package:flutter/material.dart';
import 'accessories_screen.dart';
import 'wishlist_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'shirts_screen.dart';
import 'suits_screen.dart';
import 'db_helper.dart'; // Database helper import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBHelper.instance.initDB(); // Initialize database
  runApp(MensWearApp());
}

class MensWearApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Men's Wear",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blueGrey),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedBottomIndex = 0;
  int _selectedCategoryIndex = 0;

  // Search variables
  TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  List<Map<String, dynamic>> wishlistProducts = [];
  List<Map<String, dynamic>> cartProducts = [];

  final List<String> categories = [
    'All', 'Shirts', 'Trousers', 'Suits', 'Accessories', 'Casual', 'Streetwear', 'Formal',
  ];

  final List<Map<String, dynamic>> products = [
    {'name': 'formal shirt', 'image': 'assets/formal.jpg', 'price': '1000', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal blue', 'image': 'assets/formal1.jpg', 'price': '899', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal pant', 'image': 'assets/shirt.jpg', 'price': '1299', 'isSale': true, 'category': 'Formal'},
    {'name': 'fashion purse', 'image': 'assets/purse.jpg', 'price': '999', 'isSale': true, 'category': 'Accessories'},
    {'name': 'wallet', 'image': 'assets/purse1.jpg', 'price': '799', 'isSale': true, 'category': 'Accessories'},
    // Add other products here...
  ];

  @override
  void initState() {
    super.initState();
    _loadWishlist();
    _loadCart();
  }

  Future<void> _loadWishlist() async {
    wishlistProducts = await DBHelper.instance.getWishlist();
    setState(() {});
  }

  Future<void> _loadCart() async {
    cartProducts = await DBHelper.instance.getCart();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredProducts = products.where((product) {
      String selectedCategory = categories[_selectedCategoryIndex];
      bool matchesCategory = (selectedCategory == 'All' ||
          product['category'].toString().toLowerCase() == selectedCategory.toLowerCase());
      bool matchesSearch = product['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Mens Wear', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart_outlined, color: Colors.black),
            onPressed: () => _openCartPage(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() { _searchQuery = value; });
                },
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(icon: Icon(Icons.clear), onPressed: () {
                    _searchController.clear();
                    setState(() { _searchQuery = ""; });
                  }) : null,
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              SizedBox(height: 15),

              // Categories
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final selected = index == _selectedCategoryIndex;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedCategoryIndex = index);
                        if (categories[index] == 'Shirts') {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ShirtsScreen()));
                        } else if (categories[index] == 'Accessories') {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => AccessoriesScreen()));
                        }
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 10),
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? Colors.black : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(categories[index], style: TextStyle(color: selected ? Colors.white : Colors.black)),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 20),
              Text(
                  _searchQuery.isEmpty ? 'Recommended for You' : 'Search Results',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
              ),
              SizedBox(height: 15),

              // Product Grid
              filteredProducts.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.only(top: 40), child: Text("No items found!", style: TextStyle(color: Colors.grey))))
                  : GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: filteredProducts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];
                  bool isFav = wishlistProducts.any((item) => item['name'] == product['name']);

                  return ProductCard(
                    name: product['name'],
                    imagePath: product['image'],
                    price: product['price'].toString(),
                    isSale: product['isSale'] ?? false,
                    isFavorite: isFav,
                    onFavTap: () async {
                      if (isFav) {
                        await DBHelper.instance.removeFromWishlist(product['name']);
                      } else {
                        await DBHelper.instance.addToWishlist(product);
                      }
                      _loadWishlist();
                    },
                    onAddToCart: () async {
                      await DBHelper.instance.addToCart(product);
                      _loadCart();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("${product['name']} Added to Cart!"), duration: Duration(milliseconds: 500)),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedBottomIndex,
        onTap: (index) {
          setState(() => _selectedBottomIndex = index);
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => WishlistScreen(favoriteItems: wishlistProducts)));
          } else if (index == 2) {
            _openCartPage();
          } else if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen()));
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  void _openCartPage() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => CartScreen(
      cartItems: cartProducts,
      onDelete: (idx) async {
        await DBHelper.instance.removeFromCart(cartProducts[idx]['name']);
        _loadCart();
      },
    )));
  }
}

// ---------------- ProductCard ----------------

class ProductCard extends StatelessWidget {
  final String name;
  final String imagePath;
  final String price;
  final bool isSale;
  final bool isFavorite;
  final VoidCallback onFavTap;
  final VoidCallback onAddToCart;

  ProductCard({
    required this.name,
    required this.imagePath,
    required this.price,
    required this.isSale,
    this.isFavorite = false,
    required this.onFavTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.asset(imagePath, width: double.infinity, height: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200, child: Center(child: Icon(Icons.broken_image)))),
                ),
                Positioned(
                  top: 5, right: 5,
                  child: GestureDetector(
                    onTap: onFavTap,
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.8),
                      radius: 14,
                      child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.red : Colors.grey, size: 16),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 5, right: 5,
                  child: GestureDetector(
                    onTap: onAddToCart,
                    child: CircleAvatar(
                      backgroundColor: Colors.black,
                      radius: 14,
                      child: Icon(Icons.add_shopping_cart, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1),
                Text('₹$price', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
*/

import 'package:flutter/material.dart';
import 'accessories_screen.dart';
import 'wishlist_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'shirts_screen.dart';
import 'suits_screen.dart';
import 'trousers_screen.dart';
import 'casual_screen.dart';
import 'streetwear_screen.dart';
import 'db_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBHelper.instance.initDB();
  runApp(const MensWearApp());
}

class MensWearApp extends StatelessWidget {
  const MensWearApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Men's Wear",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blueGrey),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedBottomIndex = 0;
  int _selectedCategoryIndex = 0;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  List<Map<String, dynamic>> wishlistProducts = [];
  List<Map<String, dynamic>> cartProducts = [];

  final List<String> categories = [
    'All', 'Shirts', 'Trousers', 'Suits', 'Accessories', 'Casual', 'Streetwear', 'Formal',
  ];

  final List<Map<String, dynamic>> products = [
    {'name': 'formal shirt', 'image': 'assets/formal.jpg', 'price': '1000', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes1', 'image': 'assets/formal1.jpg', 'price': '899', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes2', 'image': 'assets/formal2.jpg', 'price': '1,299', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes3', 'image': 'assets/formal3.jpg', 'price': '1,399', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes4', 'image': 'assets/formal4.jpg', 'price': '1,499', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes5', 'image': 'assets/formal5.jpg', 'price': '1,299', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes6', 'image': 'assets/formal6.jpg', 'price': '1,399', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes7', 'image': 'assets/formal7.jpg', 'price': '1,299', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes8', 'image': 'assets/shirt.jpg', 'price': '1,299', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes9', 'image': 'assets/formal8.jpg', 'price': '1,399', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes10', 'image': 'assets/formal9.jpg', 'price': '1,100', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes11', 'image': 'assets/formal10.jpg', 'price': '1,200', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes12', 'image': 'assets/shirt1.jpg', 'price': '999', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes13', 'image': 'assets/shirt2.jpg', 'price': '1,499', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes14', 'image': 'assets/shirt3.jpg', 'price': '1,199', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes15', 'image': 'assets/shirt4.jpg', 'price': '999', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes16', 'image': 'assets/shirt5.jpg', 'price': '1,299', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes17', 'image': 'assets/shirt6.jpg', 'price': '1,399', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes18', 'image': 'assets/shirt7.jpg', 'price': '899', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes19', 'image': 'assets/shirt8.jpg', 'price': '799', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes20', 'image': 'assets/shirt9.jpg', 'price': '1,099', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes21', 'image': 'assets/shirt10.jpg', 'price': '1,250', 'isSale': true, 'category': 'Formal'},
    {'name': 'formal clothes22', 'image': 'assets/shirt11.jpg', 'price': '1,350', 'isSale': true, 'category': 'Formal'},


    {"name": "combo shirts", "image": "assets/shirts.jpg", "price": "899", 'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts1", "image": "assets/shirts1.jpg", "price": "1,299",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts2", "image": "assets/shirts2.jpg", "price": "1,499",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts3", "image": "assets/shirts3.jpg", "price": "799",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts4", "image": "assets/shirts4.jpg", "price": "1,100",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts5", "image": "assets/shirts5.jpg", "price": "1,399",'isSale': true, 'category': 'Shirts'},
    {"name": "plan shirt", "image": "assets/shirts6.jpg", "price": "1,350",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts6", "image": "assets/shirts7.jpg", "price": "950",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts7", "image": "assets/shirts8.jpg", "price": "1,100",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts8", "image": "assets/shirts9.jpg", "price": "1,200",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt", "image": "assets/shirts10.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt1", "image": "assets/shirts11.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt2", "image": "assets/shirts12.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt3", "image": "assets/shirts13.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "shirts", "image": "assets/shirts14.jpg", "price": "899",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt4", "image": "assets/shirts15.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt5", "image": "assets/shirts16.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "plan shirt 17", "image": "assets/shirts17.jpg", "price": "799",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt6", "image": "assets/shirts18.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "plan shirt1", "image": "assets/shirts19.jpg", "price": "799",'isSale': true, 'category': 'Shirts'},
    {"name": "plan shirt2", "image": "assets/shirts20.jpg", "price": "799",'isSale': true, 'category': 'Shirts'},
    {"name": "plan shirt3", "image": "assets/shirts21.jpg", "price": "799",'isSale': true, 'category': 'Shirts'},
    {"name": "double pocket shirt", "image": "assets/shirts22.jpg", "price": "1,099",'isSale': true, 'category': 'Shirts'},
    {"name": "white shirt", "image": "assets/shirts23.jpg", "price": "999",'isSale': true, 'category': 'Shirts'},
    {"name": "double pocket shirt1", "image": "assets/shirts24.jpg", "price": "1,099",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts9", "image": "assets/shirts25.jpg", "price": "1,199",'isSale': true, 'category': 'Shirts'},
    {"name": "plan shirt4", "image": "assets/shirts26.jpg", "price": "799",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts10", "image": "assets/shirts27.jpg", "price": "1,499",'isSale': true, 'category': 'Shirts'},
    {"name": "combo shirts11", "image": "assets/shirts28.jpg", "price": "1,299",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt7", "image": "assets/shirts29.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "checks shirt8", "image": "assets/shirts30.jpg", "price": "1,000",'isSale': true, 'category': 'Shirts'},
    {"name": "double pocket shirt2", "image": "assets/shirts31.jpg", "price": "1,099",'isSale': true, 'category': 'Shirts'},
  ];

  @override
  void initState() {
    super.initState();
    _loadWishlist();
    _loadCart();
  }

  Future<void> _loadWishlist() async {
    final data = await DBHelper.instance.getWishlist();
    setState(() { wishlistProducts = data; });
  }

  Future<void> _loadCart() async {
    final data = await DBHelper.instance.getCart();
    setState(() { cartProducts = data; });
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredProducts = products.where((product) {
      String selectedCategory = categories[_selectedCategoryIndex];
      bool matchesCategory = (selectedCategory == 'All' ||
          product['category'].toString().toLowerCase() == selectedCategory.toLowerCase());
      bool matchesSearch = product['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Mens Wear', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
            onPressed: () => _openCartPage(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: (value) { setState(() { _searchQuery = value; }); },
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
                    _searchController.clear();
                    setState(() { _searchQuery = ""; });
                  }) : null,
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 15),

              // Categories Horizontal List
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final selected = index == _selectedCategoryIndex;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedCategoryIndex = index);
                        if (categories[index] == 'Shirts') {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const ShirtsScreen()));
                        } else if (categories[index] == 'Trousers') {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const TrousersScreen()));
                        } else if (categories[index] == 'Accessories') {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const AccessoriesScreen()));
                        } else if (categories[index] == 'Suits') {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const SuitsScreen()));
                        } else if (categories[index] == 'Casual') {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const CasualScreen()));
                        }

                        else if (categories[index] == 'Streetwear') {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const StreetwearScreen()));
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? Colors.black : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(categories[index], style: TextStyle(color: selected ? Colors.white : Colors.black)),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),
              Text(
                  _searchQuery.isEmpty ? 'Recommended for You' : 'Search Results',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 15),

              // Product Grid
              filteredProducts.isEmpty
                  ? const Center(child: Padding(padding: EdgeInsets.only(top: 40), child: Text("No items found!")))
                  : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredProducts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];
                  bool isFav = wishlistProducts.any((item) => item['productName'] == product['name']);

                  return ProductCard(
                    name: product['name'],
                    imagePath: product['image'],
                    price: product['price'].toString(),
                    isSale: product['isSale'] ?? false,
                    isFavorite: isFav,
                    onFavTap: () async {
                      if (isFav) {
                        await DBHelper.instance.removeFromWishlist(product['name']);
                      } else {
                        await DBHelper.instance.addToWishlist({
                          'productName': product['name'],
                          'price': product['price'],
                          'image': product['image'],
                        });
                      }
                      _loadWishlist();
                    },
                    onAddToCart: () async {
                      await DBHelper.instance.addToCart({
                        'productName': product['name'],
                        'price': product['price'],
                        'image': product['image'],
                      });
                      _loadCart();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("${product['name']} Added to Cart!"), duration: const Duration(milliseconds: 500)),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedBottomIndex,
        onTap: (index) {
          setState(() => _selectedBottomIndex = index);
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const WishlistScreen())).then((_) => _loadWishlist());
          } else if (index == 2) {
            _openCartPage();
          } else if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  void _openCartPage() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => CartScreen(
      cartItems: cartProducts,
      onDelete: (idx) async {
        await DBHelper.instance.removeFromCart(cartProducts[idx]['productName']);
        _loadCart();
      },
    ))).then((_) => _loadCart());
  }
}

class ProductCard extends StatelessWidget {
  final String name;
  final String imagePath;
  final String price;
  final bool isSale;
  final bool isFavorite;
  final VoidCallback onFavTap;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.name,
    required this.imagePath,
    required this.price,
    required this.isSale,
    this.isFavorite = false,
    required this.onFavTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.asset(imagePath, width: double.infinity, height: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200, child: const Center(child: Icon(Icons.broken_image)))),
                ),
                Positioned(
                  top: 5, right: 5,
                  child: GestureDetector(
                    onTap: onFavTap,
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.8),
                      radius: 14,
                      child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.red : Colors.grey, size: 16),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 5, right: 5,
                  child: GestureDetector(
                    onTap: onAddToCart,
                    child: const CircleAvatar(
                      backgroundColor: Colors.black,
                      radius: 14,
                      child: Icon(Icons.add_shopping_cart, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1),
                Text('₹$price', style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}