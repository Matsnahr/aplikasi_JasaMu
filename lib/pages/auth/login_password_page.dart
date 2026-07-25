import 'package:flutter/material.dart';
import 'login_page.dart';

class LoginPasswordPage extends StatelessWidget {
  final String phone;
  const LoginPasswordPage({super.key, required this.phone});

  @override
  Widget build(BuildContext context) {
    return LoginPage(initialPhone: phone);
  }
}
