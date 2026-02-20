import 'package:flutter/material.dart';
import 'db_helper.dart'; // DBHelper ઈમ્પોર્ટ કરો
import 'myorder_screen.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final Function(int) onDelete;

  CartScreen({required this.cartItems, required this.onDelete});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {


  void _placeOrder() async {
    if (widget.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Your cart is empty!")),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.black)),
    );

    try {
      for (var item in widget.cartItems) {

        await DBHelper.instance.addOrder({
          'productName': item['productName'] ?? item['name'] ?? 'Unknown Item',
          'price': double.tryParse(item['price'].toString().replaceAll('₹', '').replaceAll(',', '').trim()) ?? 0.0,
          'image': item['image'] ?? '',
          'quantity': item['quantity'] ?? 1,
          'date': DateTime.now().toString().split(' ')[0],
          'status': 'Pending',
        });
      }


      Navigator.pop(context);


      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Order Placed Successfully! 🎉"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      await DBHelper.instance.clearCart();


      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MyOrderScreen()),
      );
    } catch (e) {
      Navigator.pop(context);
      print("Database Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double total = 0;
    for (var item in widget.cartItems) {
      var priceValue = item['price'];
      String priceStr = priceValue != null ? priceValue.toString().replaceAll('₹', '').replaceAll(',', '').trim() : "0";
      total += double.tryParse(priceStr) ?? 0.0;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Cart', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: widget.cartItems.isEmpty
          ? const Center(child: Text("Your cart is empty!", style: TextStyle(fontSize: 16, color: Colors.grey)))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.cartItems.length,
              itemBuilder: (context, index) {
                final item = widget.cartItems[index];
                String displayName = item['productName'] ?? item['name'] ?? 'Unknown Item';
                String displayImage = item['image'] ?? '';
                String displayPrice = item['price']?.toString() ?? '0';

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        displayImage,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 60, height: 60, color: Colors.grey[300], child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                    title: Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('₹$displayPrice', style: const TextStyle(color: Colors.black87)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => widget.onDelete(index),
                    ),
                  ),
                );
              },
            ),
          ),


          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total:', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      Text('₹${total.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 22, color: Colors.black, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: _placeOrder,
                      child: const Text("Place Order Now", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}