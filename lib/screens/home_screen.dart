import 'package:flutter/material.dart';
import 'package:omar/services/auth_service.dart';
import 'package:omar/screens/login_screen.dart';
import 'package:omar/screens/calculation_screen.dart'; // Import CalculationScreen
import 'package:omar/screens/item_management_screen.dart'; // Import ItemManagementScreen
import 'package:omar/widgets/custom_button.dart'; // Import CustomButton
import 'package:omar/widgets/custom_app_bar.dart'; // Import CustomAppBar

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService _auth = AuthService();

    return Scaffold(
      appBar: CustomAppBar( // Use CustomAppBar
        title: 'الصفحة الرئيسية', // Pass the title
        appBar: AppBar(), // Pass a dummy AppBar for preferredSize
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center, // Revert alignment
            children: [
              const Text(
                '!أهلاً بك',
                textAlign: TextAlign.right, // Align text to the right
                style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.calculate),
                label: const Text('حساب التكلفة'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CalculationScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.inventory_2),
                label: const Text('إدارة العناصر'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ItemManagementScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}