import 'package:flutter/material.dart';
import 'db_helper.dart';

class AccessoriesScreen extends StatefulWidget {
  const AccessoriesScreen({Key? key}) : super(key: key);

  @override
  State<AccessoriesScreen> createState() => _AccessoriesScreenState();
}

class _AccessoriesScreenState extends State<AccessoriesScreen> {
  List<Map<String, dynamic>> dbWishlist = [];

  final List<Map<String, String>> accessoriesList = [
    {"name": "fashion purse", "image": "assets/purse.jpg", "price": "999"},
    {"name": "wallet", "image": "assets/purse1.jpg", "price": "799"},
    {"name": "fashionable wallet", "image": "assets/purse2.jpg", "price": "1299"},
    {"name": "Mens Wallet", "image": "assets/purse3.jpg", "price": "599"},
    {"name": "purse", "image": "assets/purse4.jpg", "price": "499"},
    {"name": "belt", "image": "assets/belt.jpg", "price": "399"},
    {"name": "modern belt", "image": "assets/belt1.jpg", "price": "999"},
    {"name": "fashion belt", "image": "assets/belt2.jpg", "price": "299"},
    {"name": "belt", "image": "assets/belt3.jpg", "price": "599"},
    {"name": "belt", "image": "assets/belt4.jpg", "price": "699"},
    {"name": "fancy watch", "image": "assets/watch.jpg", "price": "999"},
    {"name": "modern watch", "image": "assets/watch1.jpg", "price": "1999"},
    {"name": "watch", "image": "assets/watch2.jpg", "price": "1099"},
    {"name": "men's watch", "image": "assets/watch3.jpg", "price": "1200"},
    {"name": "watch", "image": "assets/watch4.jpg", "price": "1500"},
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentWishlist();
  }

  // ડેટાબેઝમાંથી વિશલિસ્ટ લોડ કરવી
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
        title: const Text("Accessories", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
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
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: accessoriesList.length,
          itemBuilder: (context, index) {
            final item = accessoriesList[index];
            bool isFavorite = dbWishlist.any((element) => element['productName'] == item['name']);

            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5, spreadRadius: 2),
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
                          ),
                        ),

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
                                SnackBar(content: Text("${item['name']} added to cart!"), duration: const Duration(seconds: 1)),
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
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['name']!,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹${item['price']}",
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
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