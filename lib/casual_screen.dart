import 'package:flutter/material.dart';
import 'db_helper.dart';

class CasualScreen extends StatefulWidget {
  const CasualScreen({Key? key}) : super(key: key);

  @override
  _CasualScreenState createState() => _CasualScreenState();
}

class _CasualScreenState extends State<CasualScreen> {
  // ડેટાબેઝમાંથી લાવેલું વિશલિસ્ટ અહીં સેવ થશે
  List<Map<String, dynamic>> dbWishlist = [];

  final List<Map<String, dynamic>> casualList = [
    {"name": "Casual Shirt", "image": "assets/casual1.jpg", "price": "799"},
    {"name": "casual pant", "image": "assets/casual2.jpg", "price": "1,999"},
    {"name": "Regular Fit Shirt", "image": "assets/casual3.jpg", "price": "1,499"},
    {"name": "Casual Shirts", "image": "assets/casual4.jpg", "price": "650"},
    {"name": "casual clothes", "image": "assets/casual5.jpg", "price": "1,200"},
    {"name": "Checked Casual Shirt", "image": "assets/casual6.jpg", "price": "899"},
    {"name": "casuaal Shirt", "image": "assets/casual7.jpg", "price": "1,099"},
    {"name": "Casual Bomber pant", "image": "assets/casual8.jpg", "price": "2,499"},
    {"name": "Oversized shirts", "image": "assets/casual9.jpg", "price": "999"},
    {"name": "Casual Pants", "image": "assets/casual10.jpg", "price": "1,100"},
    {"name": "casual clothe", "image": "assets/casual11.jpg", "price": "1,399"},
    {"name": "Solid Casual Shirt", "image": "assets/casual12.jpg", "price": "850"},
    {"name": "casuall Shirt", "image": "assets/casual13.jpg", "price": "450"},
    {"name": "casual black", "image": "assets/casual14.jpg", "price": "1,299"},
    {"name": "lines casual shirt", "image": "assets/casual15.jpg", "price": "1,550"},
    {"name": "Casual Knit Sweater", "image": "assets/casual16.jpg", "price": "1,599"},
    {"name": "Striped Shirt", "image": "assets/casual17.jpg", "price": "499"},
    {"name": "Casual T-Shirt", "image": "assets/casual18.jpg", "price": "1,150"},
    {"name": "black pant", "image": "assets/casual19.jpg", "price": "1,850"},
    {"name": "White pant", "image": "assets/casual20.jpg", "price": "1,299"},
    {"name": "Basic pants", "image": "assets/casual21.jpg", "price": "1,399"},
    {"name": "Basic cement shirts", "image": "assets/casual22.jpg", "price": "1,499"},
    {"name": "casual pantss", "image": "assets/casual23.jpg", "price": "999"},
    {"name": "crem casual shirts", "image": "assets/casual24.jpg", "price": "1,099"},
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentWishlist();
  }

  // ડેટાબેઝમાંથી ડેટા ખેંચીને લિસ્ટ અપડેટ કરવાનું ફંક્શન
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
        title: const Text("Casual Wear",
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
          itemCount: casualList.length,
          itemBuilder: (context, index) {
            final item = casualList[index];

            // ચેક કરો કે આ પ્રોડક્ટ પહેલેથી વિશલિસ્ટમાં છે કે નહીં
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

                        // Wishlist Button Logic
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () async {
                              if (isFavorite) {
                                // જો ફેવરિટ હોય તો રિમૂવ કરો
                                await DBHelper.instance.removeFromWishlist(item['name']!);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("${item['name']} removed from wishlist"), duration: const Duration(milliseconds: 700)),
                                );
                              } else {
                                // જો ફેવરિટ ન હોય તો એડ કરો
                                await DBHelper.instance.addToWishlist({
                                  'productName': item['name'],
                                  'price': item['price'],
                                  'image': item['image'],
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("${item['name']} added to wishlist"), duration: const Duration(milliseconds: 700)),
                                );
                              }
                              // ફેરફાર કર્યા પછી લિસ્ટ ફરીથી લોડ કરો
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