import 'package:flutter/material.dart';
import 'db_helper.dart';

class TrousersScreen extends StatefulWidget {
  const TrousersScreen({Key? key}) : super(key: key);

  @override
  _TrousersScreenState createState() => _TrousersScreenState();
}

class _TrousersScreenState extends State<TrousersScreen> {
  List<Map<String, dynamic>> dbWishlist = [];

  final List<Map<String, dynamic>> trousersList = [
    {"name": "trouser", "image": "assets/trouser.jpg", "price": "1,099"},
    {"name": "black Trouser", "image": "assets/trouser1.jpg", "price": "999"},
    {"name": "trouserr", "image": "assets/trouser2.jpg", "price": "999"},
    {"name": "trouser brown", "image": "assets/trouser3.jpg", "price": "899"},
    {"name": "combo trouser", "image": "assets/trouser4.jpg", "price": "1,100"},
    {"name": "combo trousers", "image": "assets/trouser5.jpg", "price": "1,050"},
    {"name": "combo trouserss", "image": "assets/trouser6.jpg", "price": "1,350"},
    {"name": "combo trousersss", "image": "assets/trouser7.jpg", "price": "1,250"},
    {"name": "combo", "image": "assets/trouser8.jpg", "price": "1,450"},
    {"name": "white", "image": "assets/trouser9.jpg", "price": "850"},
    {"name": "combos", "image": "assets/trouser10.jpg", "price": "1,350"},
    {"name": "whhites trouser", "image": "assets/trouser11.jpg", "price": "1,350"},
    {"name": "cream trouser", "image": "assets/trouser12.jpg", "price": "950"},
    {"name": "cement trouser", "image": "assets/trouser13.jpg", "price": "850"},
    {"name": "brown trouser", "image": "assets/trouser14.jpg", "price": "750"},
    {"name": "creamss trouser", "image": "assets/trouser15.jpg", "price": "990"},
    {"name": "combosss trouser", "image": "assets/trouser16.jpg", "price": "1,350"},
    {"name": " cement  colour trouser", "image": "assets/trouser17.jpg", "price": "1,050"},
    {"name": "chocolate trouser", "image": "assets/trouser18.jpg", "price": "999"},
    {"name": "whitess trouser", "image": "assets/trouser19.jpg", "price": "850"},
    {"name": "brown trouser", "image": "assets/trouser20.jpg", "price": "955"},
    {"name": "lines trouser", "image": "assets/trouser21.jpg", "price": "555"},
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
        title: const Text("Men's Trousers",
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
          itemCount: trousersList.length,
          itemBuilder: (context, index) {
            final item = trousersList[index];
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