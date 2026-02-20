import 'package:flutter/material.dart';
import 'db_helper.dart';

class SuitsScreen extends StatefulWidget {
  const SuitsScreen({Key? key}) : super(key: key);

  @override
  _SuitsScreenState createState() => _SuitsScreenState();
}

class _SuitsScreenState extends State<SuitsScreen> {
  List<Map<String, dynamic>> dbWishlist = [];


  final List<Map<String, dynamic>> suitsList = [
    {"name": "black fancy suits", "image": "assets/suits.jpg", "price": "4,999"},
    {"name": "Classic suits", "image": "assets/suits1.jpg", "price": "5,500"},
    {"name": "blue Formal", "image": "assets/suits2.jpg", "price": "3,999"},
    {"name": "suits", "image": "assets/suits3.jpg", "price": "2,999"},
    {"name": "wedding Suit", "image": "assets/suits4.jpg", "price": "4,200"},
    {"name": "modern suits", "image": "assets/suits5.jpg", "price": "6,500"},
    {"name": "Party Wear Pink", "image": "assets/suits6.jpg", "price": "5,100"},
    {"name": "purple suits", "image": "assets/suits7.jpg", "price": "5,200"},
    {"name": "Office Wear", "image": "assets/suits8.jpg", "price": "3,500"},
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Suits Collection",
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
            childAspectRatio: 0.68,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: suitsList.length,
          itemBuilder: (context, index) {
            final suit = suitsList[index];
            bool isFavorite = dbWishlist.any((item) => item['productName'] == suit['name']);

            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Image Section ---
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                          child: Image.asset(
                            suit['image']!,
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
                                await DBHelper.instance.removeFromWishlist(suit['name']!);
                              } else {
                                await DBHelper.instance.addToWishlist({
                                  'productName': suit['name'],
                                  'price': suit['price'],
                                  'image': suit['image'],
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
                      ],
                    ),
                  ),


                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          suit['name']!,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "₹${suit['price']}",
                              style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 15),
                            ),


                            InkWell(
                              onTap: () async {
                                await DBHelper.instance.addToCart({
                                  'productName': suit['name'],
                                  'price': suit['price'],
                                  'image': suit['image'],
                                });
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text("${suit['name']} added to Cart!"),
                                      duration: const Duration(seconds: 1),
                                      backgroundColor: Colors.indigo,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.indigo,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.add_shopping_cart,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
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