import 'package:flutter/material.dart';
import 'db_helper.dart';

class ShirtsScreen extends StatefulWidget {
  const ShirtsScreen({Key? key}) : super(key: key);

  @override
  _ShirtsScreenState createState() => _ShirtsScreenState();
}

class _ShirtsScreenState extends State<ShirtsScreen> {
  List<Map<String, dynamic>> dbWishlist = [];


  final List<Map<String, dynamic>> shirtsList = [
    {"name": "combo shirts", "image": "assets/shirts.jpg", "price": "899"},
    {"name": "combo shirts1", "image": "assets/shirts1.jpg", "price": "1,299"},
    {"name": "combo shirts2", "image": "assets/shirts2.jpg", "price": "1,499"},
    {"name": "combo shirts3", "image": "assets/shirts3.jpg", "price": "799"},
    {"name": "combo shirts4", "image": "assets/shirts4.jpg", "price": "1,100"},
    {"name": "combo shirts5", "image": "assets/shirts5.jpg", "price": "1,399"},
    {"name": "plan shirt", "image": "assets/shirts6.jpg", "price": "1,350"},
    {"name": "combo shirts6", "image": "assets/shirts7.jpg", "price": "950"},
    {"name": "combo shirts7", "image": "assets/shirts8.jpg", "price": "1,100"},
    {"name": "combo shirts8", "image": "assets/shirts9.jpg", "price": "1,200"},
    {"name": "checks shirt", "image": "assets/shirts10.jpg", "price": "1,000"},
    {"name": "checks shirt1", "image": "assets/shirts11.jpg", "price": "1,000"},
    {"name": "checks shirt2", "image": "assets/shirts12.jpg", "price": "1,000"},
    {"name": "checks shirt3", "image": "assets/shirts13.jpg", "price": "1,000"},
    {"name": "shirts", "image": "assets/shirts14.jpg", "price": "899"},
    {"name": "checks shirt4", "image": "assets/shirts15.jpg", "price": "1,000"},
    {"name": "checks shirt5", "image": "assets/shirts16.jpg", "price": "1,000"},
    {"name": "plan shirt", "image": "assets/shirts17.jpg", "price": "799"},
    {"name": "checks shirt6", "image": "assets/shirts18.jpg", "price": "1,000"},
    {"name": "plan shirt1", "image": "assets/shirts19.jpg", "price": "799"},
    {"name": "plan shirt2", "image": "assets/shirts20.jpg", "price": "799"},
    {"name": "plan shirt3", "image": "assets/shirts21.jpg", "price": "799"},
    {"name": "double pocket shirt", "image": "assets/shirts22.jpg", "price": "1,099"},
    {"name": "white shirt", "image": "assets/shirts23.jpg", "price": "999"},
    {"name": "double pocket shirt1", "image": "assets/shirts24.jpg", "price": "1,099"},
    {"name": "combo shirts9", "image": "assets/shirts25.jpg", "price": "1,199"},
    {"name": "plan shirt4", "image": "assets/shirts26.jpg", "price": "799"},
    {"name": "combo shirts10", "image": "assets/shirts27.jpg", "price": "1,499"},
    {"name": "combo shirts11", "image": "assets/shirts28.jpg", "price": "1,299"},
    {"name": "checks shirt7", "image": "assets/shirts29.jpg", "price": "1,000"},
    {"name": "checks shirt8", "image": "assets/shirts30.jpg", "price": "1,000"},
    {"name": "double pocket shirt2", "image": "assets/shirts31.jpg", "price": "1,099"}
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentWishlist();
  }

  Future<void> _loadCurrentWishlist() async {
    final items = await DBHelper.instance.getWishlist();
    setState(() {
      dbWishlist = items;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Men's Shirts", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: shirtsList.length,
          itemBuilder: (context, index) {
            final shirt = shirtsList[index];
            bool isFavorite = dbWishlist.any((item) => item['productName'] == shirt['name']);

            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                          child: Image.asset(
                            shirt['image']!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(color: Colors.grey.shade200, child: const Center(child: Icon(Icons.image_not_supported))),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () async {
                              if (isFavorite) {
                                await DBHelper.instance.removeFromWishlist(shirt['name']!);
                              } else {
                                await DBHelper.instance.addToWishlist({
                                  'productName': shirt['name'],
                                  'price': shirt['price'],
                                  'image': shirt['image'],
                                });
                              }
                              _loadCurrentWishlist();
                            },
                            child: CircleAvatar(
                              backgroundColor: Colors.white.withOpacity(0.8),
                              radius: 16,
                              child: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                                color: isFavorite ? Colors.red : Colors.grey,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () async {
                              await DBHelper.instance.addToCart({
                                'productName': shirt['name'],
                                'price': shirt['price'],
                                'image': shirt['image'],
                              });
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("${shirt['name']} added to cart!"),
                                    duration: const Duration(seconds: 1),
                                    backgroundColor: Colors.black87,
                                  ),
                                );
                              }
                            },
                            child: const CircleAvatar(
                              backgroundColor: Colors.black,
                              radius: 16,
                              child: Icon(
                                Icons.add_shopping_cart,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shirt['name']!,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "₹${shirt['price']}",
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}