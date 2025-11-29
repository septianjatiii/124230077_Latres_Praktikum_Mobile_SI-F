import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/auth_page.dart';
import 'pages/home_page.dart';

void main() {
  runApp(MyApp()); 
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsi PAM',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: SplashScreenApp(),
      debugShowCheckedModeBanner: false,
    );
  }
}


class SplashScreenApp extends StatefulWidget {
  @override
  _SplashScreenAppState createState() => _SplashScreenAppState();
}

class _SplashScreenAppState extends State<SplashScreenApp> {
  String? currentUser;  // Menyimpan username user saat ini
  bool loaded = false;  // Menandai apakah pengecekan login sudah selesai

  @override
  void initState() {
    super.initState();
    checkLogin(); // Cek login saat splash muncul
  }

 
  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      currentUser = prefs.getString("currentUser");
      loaded = true; // Proses sudah selesai
    });
  }

  // BUILD UI  
  @override
  Widget build(BuildContext context) {
    // Jika masih memuat data → tampilkan loading
    if (!loaded) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    // Jika belum login → tampilkan halaman autentikasi
    // Jika sudah login → tampilkan HomePage
    return currentUser == null
        ? AuthPage()
        : HomePage(username: currentUser!);
  }
}
