import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'home_page.dart';

class AuthPage extends StatefulWidget {
  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool loading = true;
  String? username;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final user = await AuthService.getLoggedInUser();
    setState(() {
      username = user;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (username != null) {
      // Sudah login -> langsung ke Home
      return HomePage(username: username!);
    }

    // Jika belum login -> tampilkan halaman Login
    return LoginPage();
  }
}
