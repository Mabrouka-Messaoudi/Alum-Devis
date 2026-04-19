import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final bool obscureText;
  final void Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextEditingController? controller; // Added controller parameter
  final TextAlign textAlign; // Add this parameter
  final Widget? prefixIcon;    // new
  final Widget? suffixIcon;    // new

  const CustomTextField({
    super.key,
    required this.hintText,
    this.obscureText = false,
    this.onChanged,
    this.validator,
    this.keyboardType,
    this.controller, // Added controller to constructor
    this.textAlign = TextAlign.right, // Default to right alignment
    this.prefixIcon,           // new
    this.suffixIcon,           // new
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller, // Pass controller to TextFormField
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon,   // new
        suffixIcon: suffixIcon,   // new
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[200],
      ),
      obscureText: obscureText,
      onChanged: onChanged,
      validator: validator,
      keyboardType: keyboardType,
      textAlign: textAlign, // Pass the textAlign parameter
    );
  }
}