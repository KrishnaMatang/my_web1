import 'package:flutter/material.dart';

class CheckoutScreen extends StatelessWidget {
  final double totalAmount;
  final List cartItems;

  CheckoutScreen({required this.totalAmount, required this.cartItems});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Checkout"), backgroundColor: Colors.white, foregroundColor: Colors.black),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text("Deliver to:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.location_on, color: Colors.orange),
              title: Text("Home Address"),
              subtitle: Text("Tamaru saved address ahi dekhase..."),
              trailing: Icon(Icons.chevron_right),
              onTap: () {

              },
            ),
            Divider(),


            SizedBox(height: 10),
            Text("Order Summary", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Expanded(
              child: ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(cartItems[index]['name']),
                    trailing: Text("₹${cartItems[index]['price']}"),
                  );
                },
              ),
            ),

            // 3. Payment Method
            Divider(),
            ListTile(
              title: Text("Payment Method"),
              trailing: Text("Cash on Delivery"),
              onTap: () {

              },
            ),


            Container(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Total Amount", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text("₹$totalAmount", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                      onPressed: () {

                        _showSuccessDialog(context);
                      },
                      child: Text("Confirm Order", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Order Success!"),
        content: Text("Tamaro order confirm thai gayo chhe."),
        actions: [
          TextButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: Text("OK"),
          )
        ],
      ),
    );
  }
}