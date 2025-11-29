import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController userC = TextEditingController();
  final TextEditingController passC = TextEditingController();

  String? errorMsg;
  bool loading = false;

  @override
  void dispose() {
    userC.dispose();
    passC.dispose();
    super.dispose();
  }

  Future<void> login() async {
    setState(() {
      loading = true;
      errorMsg = null;
    });

    final result = await AuthService.login(
      username: userC.text.trim(),
      password: passC.text,
    );

    if (result == "success") {
      // Login sukses -> navigate ke Home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePage(username: userC.text.trim()),
        ),
      );
    } else {
      // tampilkan pesan error
      setState(() {
        loading = false;
        errorMsg = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.lock, size: 90, color: Colors.deepPurple),
                SizedBox(height: 20),
                Text("Welcome Back", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text("Login to continue", style: TextStyle(color: Colors.grey[700])),
                SizedBox(height: 30),

                // Username field
                TextField(
                  controller: userC,
                  decoration: InputDecoration(
                    labelText: "Username",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                SizedBox(height: 16),

                // Password field
                TextField(
                  controller: passC,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),

                if (errorMsg != null) ...[
                  SizedBox(height: 16),
                  Text(errorMsg!, style: TextStyle(color: Colors.red, fontSize: 14)),
                ],

                SizedBox(height: 24),

                // Login button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: loading ? null : login,
                    child: loading ? CircularProgressIndicator(color: Colors.white) : Text("Login", style: TextStyle(fontSize: 16, color:Colors.white)),
                  ),
                ),

                SizedBox(height: 24),

                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterPage()));
                  },
                  child: Text(
                    "Don't have an account? Register",
                    style: TextStyle(color: Colors.deepPurple, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
