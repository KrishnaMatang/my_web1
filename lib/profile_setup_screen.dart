import 'package:flutter/material.dart';
import 'home_page.dart';
import 'db_helper.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  String? selectedSize;
  final List<String> sizes = ["S", "M", "L", "XL"];

  bool formal = false;
  bool casual = false;
  bool streetwear = false;

  /// Save to database and continue
  void _continueToApp() async {
    if (selectedSize == null || (!formal && !casual && !streetwear)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select size & at least one style"),
        ),
      );
      return;
    }


    await DBHelper.instance.saveUserPreferences({
      'size': selectedSize,
      'formal': formal ? 1 : 0,
      'casual': casual ? 1 : 0,
      'streetwear': streetwear ? 1 : 0,
    });

    print("Saved to DB -> Size: $selectedSize, Formal: $formal, Casual: $casual, Streetwear: $streetwear");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile Setup"),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Size Preference
            const Text(
              "Select Your Size",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: sizes.map((size) {
                return ChoiceChip(
                  label: Text(size),
                  selected: selectedSize == size,
                  selectedColor: Colors.black,
                  labelStyle: TextStyle(color: selectedSize == size ? Colors.white : Colors.black),
                  onSelected: (_) {
                    setState(() {
                      selectedSize = size;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 30),

            /// Style Interests
            const Text(
              "Style Interests",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              title: const Text("Formal"),
              value: formal,
              activeColor: Colors.black,
              onChanged: (val) => setState(() => formal = val!),
            ),
            CheckboxListTile(
              title: const Text("Casual"),
              value: casual,
              activeColor: Colors.black,
              onChanged: (val) => setState(() => casual = val!),
            ),
            CheckboxListTile(
              title: const Text("Streetwear"),
              value: streetwear,
              activeColor: Colors.black,
              onChanged: (val) => setState(() => streetwear = val!),
            ),

            const Spacer(),

            /// Continue Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _continueToApp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  "CONTINUE",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
