import 'package:flutter/material.dart';
import 'package:omar/services/auth_service.dart';
import 'package:omar/screens/login_screen.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final AppBar appBar;

  const CustomAppBar({
    super.key,
    required this.title,
    required this.appBar,
  });

  @override
  Widget build(BuildContext context) {
    final AuthService _auth = AuthService();

    return AppBar(
      title: Text(title),
      elevation: 0.0,
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          icon: const Icon(Icons.person),
          label: const Text('تسجيل الخروج'),
          onPressed: () async {
            await _auth.signOut();
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(appBar.preferredSize.height);
}