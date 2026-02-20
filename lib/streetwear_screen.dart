import 'package:flutter/material.dart';
import 'db_helper.dart';

class StreetwearScreen extends StatefulWidget {
  const StreetwearScreen({Key? key}) : super(key: key);

  @override
  _StreetwearScreenState createState() => _StreetwearScreenState();
}

class _StreetwearScreenState extends State<StreetwearScreen> {
  List<Map<String, dynamic>> dbWishlist = [];

  final List<Map<String, dynamic>> streetwearList = [
    {"name": "streetwear", "image": "assets/street1.jpg", "price": "1,499"},
    {"name": "streetweaar", "image": "assets/street2.jpg", "price": "1,299"},
    {"name": "streetwearr", "image": "assets/street3.jpg", "price": "799"},
    {"name": "street", "image": "assets/street4.jpg", "price": "1,899"},
    {"name": "baggy jeans", "image": "assets/street5.jpg", "price": "1,599"},
    {"name": "Street Bomber shirt", "image": "assets/street6.jpg", "price": "1,499"},
    {"name": "Sweatshirt", "image": "assets/street7.jpg", "price": "1,199"},
    {"name": "Utility Pants", "image": "assets/street8.jpg", "price": "1,350"},
    {"name": "streett", "image": "assets/street9.jpg", "price": "499"},
    {"name": "street shirts", "image": "assets/street10.jpg", "price": "1,199"},
    {"name": "jacket street", "image": "assets/street11.jpg", "price": "899"},
    {"name": "street clothes", "image": "assets/street12.jpg", "price": "1,150"},
    {"name": "streetwear clothes", "image": "assets/street13.jpg", "price": "1,350"},
    {"name": "white jacket", "image": "assets/street14.jpg", "price": "1,250"},
    {"name": "street formal clothes", "image": "assets/street15.jpg", "price": "1,050"},
    {"name": "street jacket", "image": "assets/street16.jpg", "price": "1,030"},
    {"name": "streetwear formal clothes", "image": "assets/street17.jpg", "price": "1,550"},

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
        title: const Text("Streetwear Collection",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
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
          itemCount: streetwearList.length,
          itemBuilder: (context, index) {
            final item = streetwearList[index];
            bool isFavorite = dbWishlist.any((fav) => fav['productName'] == item['name']);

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
                            item['image']!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(color: Colors.grey.shade200,
                                    child: const Center(child: Icon(Icons.image_not_supported))),
                          ),
                        ),
                        // Wishlist Button
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () async {
                              if (isFavorite) {
                                await DBHelper.instance.removeFromWishlist(item['name']!);
                              } else {
                                await DBHelper.instance.addToWishlist({
                                  'productName': item['name'],
                                  'price': item['price'],
                                  'image': item['image'],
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
                        // Add to Cart Button
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () async {
                              await DBHelper.instance.addToCart({
                                'productName': item['name'],
                                'price': item['price'],
                                'image': item['image'],
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("${item['name']} added to cart!"),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.black87,
                                ),
                              );
                            },
                            child: const CircleAvatar(
                              backgroundColor: Colors.black,
                              radius: 16,
                              child: Icon(Icons.add_shopping_cart, color: Colors.white, size: 18),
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
                          item['name']!,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "₹${item['price']}",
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