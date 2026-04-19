import 'package:flutter/material.dart';
import 'package:omar/services/auth_service.dart';
import 'package:omar/services/firestore_service.dart';
import 'package:omar/screens/login_screen.dart'; // added
import 'package:omar/widgets/custom_text_field.dart';
import 'package:omar/widgets/custom_button.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final AuthService _auth = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();

  String nom = '';
  String prenom = '';
  String email = '';
  String password = '';
  String local = '';
  String metier = '';
  String error = '';
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        backgroundColor: Colors.transparent,
        leading: const BackButton(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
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
            child: Card(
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
                        'حساب جديد',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 32),
                      CustomTextField(
                        hintText: 'الاسم (Nom)',
                        prefixIcon: const Icon(Icons.person),
                        validator: (val) => val!.isEmpty ? 'أدخل الاسم' : null,
                        onChanged: (val) => setState(() => nom = val),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hintText: 'اللقب (Prenom)',
                        prefixIcon: const Icon(Icons.person_outline),
                        validator: (val) => val!.isEmpty ? 'أدخل اللقب' : null,
                        onChanged: (val) => setState(() => prenom = val),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hintText: 'المحل (Local)',
                        prefixIcon: const Icon(Icons.store),
                        validator: (val) => val!.isEmpty ? 'أدخل المحل' : null,
                        onChanged: (val) => setState(() => local = val),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hintText: 'المهنة (Metier)',
                        prefixIcon: const Icon(Icons.work),
                        validator: (val) => val!.isEmpty ? 'أدخل المهنة' : null,
                        onChanged: (val) => setState(() => metier = val),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hintText: 'البريد الإلكتروني',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email),
                        validator: (val) => val!.isEmpty ? 'أدخل البريد الإلكتروني' : null,
                        onChanged: (val) => setState(() => email = val),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hintText: 'كلمة المرور',
                        obscureText: _obscurePassword,
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        validator: (val) => val!.length < 6 ? 'أدخل كلمة مرور لا تقل عن 6 أحرف' : null,
                        onChanged: (val) => setState(() => password = val),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 24),
                      _isLoading 
                        ? const CircularProgressIndicator()
                        : CustomButton(
                            text: 'تسجيل',
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                setState(() {
                                  _isLoading = true;
                                  error = '';
                                });

                                dynamic result = await _auth.signUpWithEmailAndPassword(email, password);
                                
                                if (result == null) {
                                  setState(() {
                                    error = 'تعذر إنشاء الحساب يرجى التأكد من صحة البيانات';
                                    _isLoading = false;
                                  });
                                } else {
                                  try {
                                    // Add user profile data to Firestore
                                    await _firestoreService.createUserProfile(result.uid, {
                                      'nom': nom,
                                      'prenom': prenom,
                                      'email': email,
                                      'local': local,
                                      'metier': metier,
                                      'createdAt': DateTime.now().toIso8601String(),
                                    });
                                    
                                    // Sign out immediately so they have to log in manually
                                    await _auth.signOut();
                                    
                                    if (mounted) {
                                      setState(() {
                                        _isLoading = false;
                                      });

                                      // Show success message and pop back to login
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('تم إنشاء الحساب بنجاح! الرجاء تسجيل الدخول')),
                                      );
                                      Navigator.pop(context);
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      setState(() {
                                        error = 'حدث خطأ أثناء حفظ البيانات: ${e.toString()}';
                                        _isLoading = false;
                                      });
                                    }
                                  }
                                }
                              }
                            },
                          ),
                      const SizedBox(height: 12.0),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 14.0),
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
