import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'myorder_screen.dart';
import 'shipping_address.dart';
import 'payment_method.dart';
import 'settings_screen.dart';
import 'db_helper.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black), // Back button માટે
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade200,
                    child: const Icon(Icons.person, size: 50, color: Colors.grey),
                  ),
                  const Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: Colors.black,
                      child: Icon(Icons.edit, size: 15, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),


            FutureBuilder<Map<String, dynamic>?>(
              future: DBHelper.instance.getUser(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }


                final String name = snapshot.data?['name'] ?? 'User Name';
                final String email = snapshot.data?['email'] ?? 'user@email.com';

                return Column(
                  children: [
                    Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(email, style: const TextStyle(color: Colors.grey)),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),

            _buildProfileItem(context, Icons.shopping_bag_outlined, 'My Orders'),
            _buildProfileItem(context, Icons.location_on_outlined, 'Shipping Address'),
            _buildProfileItem(context, Icons.payment_outlined, 'Payment Methods'),
            _buildProfileItem(context, Icons.settings_outlined, 'Settings'),

            const Divider(height: 40, thickness: 1, indent: 20, endIndent: 20),

            _buildProfileItem(context, Icons.logout, 'Logout', color: Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(BuildContext context, IconData icon, String title, {Color color = Colors.black}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: () {

        if (title == 'My Orders') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => MyOrderScreen()));
        } else if (title == 'Shipping Address') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ShippingAddressScreen()));
        } else if (title == 'Payment Methods') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentMethodScreen()));
        } else if (title == 'Settings') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage()));
        } else if (title == 'Logout') {
          _showLogoutDialog(context);
        }
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
          TextButton(
            onPressed: () async {
              await DBHelper.instance.logoutUser();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                );
              }
            },
            child: const Text("Yes", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}