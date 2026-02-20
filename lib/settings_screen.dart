import 'package:flutter/material.dart';
import 'package:my_web/login_screen.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isDarkMode = false;
  final String selectedLanguage = 'English';

  @override
  Widget build(BuildContext context) {

    Color bgColor = isDarkMode ? Colors.black87 : Colors.white;
    Color textColor = isDarkMode ? Colors.white : Colors.black;
    Color iconColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Settings", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: bgColor,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          _buildSectionTitle("APP SETTINGS"),
          SwitchListTile(
            secondary: Icon(Icons.dark_mode_outlined, color: iconColor),
            title: Text("Dark Mode", style: TextStyle(color: textColor)),
            value: isDarkMode,
            activeColor: Colors.blue,
            onChanged: (bool value) {
              setState(() {
                isDarkMode = value;
              });
            },
          ),
          const Divider(),
          _buildSectionTitle("ACCOUNT"),
          _buildSettingItem(Icons.lock_outline, "Change Password", null, textColor, iconColor, () {
            _showChangePasswordDialog();
          }),
          _buildSettingItem(Icons.language, "Language", selectedLanguage, textColor, iconColor, () {}),
          const Divider(),
          _buildSectionTitle("SUPPORT"),
          _buildSettingItem(Icons.help_outline, "Help Center", null, textColor, iconColor, () {
            _showSimpleDialog("Help Center", "Contact: support@menswear.com\nPhone: +91 92650 73780");
          }),
          _buildSettingItem(Icons.info_outline, "About Mens Wear App", null, textColor, iconColor, () {
            showAboutDialog(
              context: context,
              applicationName: "Mens Wear App",
              applicationVersion: "1.0.0",
              applicationIcon: const Icon(Icons.shopping_bag, size: 50, color: Colors.blue),
              children: [
                const Text("This is a premium Mens Wear shopping application providing the latest fashion trends.")
              ],
            );
          }),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: () => _showLogoutDialog(),
              child: const Text("Logout", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showSimpleDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Password"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            TextField(decoration: InputDecoration(labelText: "Old Password"), obscureText: true),
            TextField(decoration: InputDecoration(labelText: "New Password"), obscureText: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Update")),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
          TextButton(
            onPressed: () {

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
                    (route) => false,
              );
            },
            child: const Text("Yes", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String? subtitle, Color tColor, Color iColor, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: iColor),
      title: Text(title, style: TextStyle(color: tColor, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: Colors.grey)) : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }
}