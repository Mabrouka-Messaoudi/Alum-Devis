import 'package:flutter/material.dart';
import 'package:omar/services/auth_service.dart';
import 'package:omar/screens/home_screen.dart';
import 'package:omar/screens/registration_screen.dart'; // Import RegistrationScreen
import 'package:omar/widgets/custom_text_field.dart';
import 'package:omar/widgets/custom_button.dart';
import 'package:omar/services/firestore_service.dart'; // Import FirestoreService

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final FirestoreService _firestoreService = FirestoreService(); // Instantiate FirestoreService
  final _formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';
  String error = '';
  bool _obscurePassword = true;  // new
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        backgroundColor: Colors.transparent, // Make app bar transparent
      ),
      extendBodyBehindAppBar: true, // Extend body behind app bar
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.8),
              Theme.of(context).colorScheme.secondary.withOpacity(0.8),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Card(                         // wrap in Card
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'أهلاً بعودتك!',
                        textAlign: TextAlign.center, // Keep text centered
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.black87, // Changed from white to black87 since background is card
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 32),
                      CustomTextField(
                        hintText: 'البريد الإلكتروني',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email), // new
                        validator: (val) => val!.isEmpty ? 'أدخل البريد الإلكتروني' : null,
                        onChanged: (val) {
                          setState(() => email = val);
                        },
                        textAlign: TextAlign.right, // Align text to the right
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hintText: 'كلمة المرور',
                        obscureText: _obscurePassword,          // changed
                        prefixIcon: const Icon(Icons.lock),     // new
                        suffixIcon: IconButton(                // new
                          icon: Icon(_obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        validator: (val) =>
                            val!.length < 6 ? 'أدخل كلمة مرور لا تقل عن 6 أحرف' : null,
                        onChanged: (val) {
                          setState(() => password = val);
                        },
                        textAlign: TextAlign.right, // Align text to the right
                      ),
                      const SizedBox(height: 24),
                      _isLoading
                          ? const CircularProgressIndicator()
                          : CustomButton(
                        text: 'تسجيل الدخول',
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() {
                              _isLoading = true;
                              error = '';
                            });
                            dynamic result = await _auth.signInWithEmailAndPassword(
                                email, password);
                            if (result == null) {
                              if (mounted) {
                                setState(() {
                                  error = 'تعذر تسجيل الدخول باستخدام هذه البيانات';
                                  _isLoading = false;
                                });
                              }
                            } else {
                              // Check and create default items for the user
                              await _firestoreService.checkAndCreateDefaultItems();
                             }
                           }
                         },
                       ),
                       const SizedBox(height: 12.0),
                       Text(
                         error,
                         textAlign: TextAlign.center,
                         style: const TextStyle(color: Colors.redAccent, fontSize: 14.0), // Adjusted error text color
                       ),
                       const SizedBox(height: 16.0),
                       TextButton(
                         onPressed: () {
                           Navigator.push(
                             context,
                             MaterialPageRoute(builder: (context) => const RegistrationScreen()),
                           );
                         },
                         child: const Text('ليس لديك حساب؟ إنشاء حساب جديد', style: TextStyle(fontWeight: FontWeight.bold)),
                       ),
                     ],
                   ),
                 ),
               ),
             ),
           ),
         ),
       ),
     );
   }
 }