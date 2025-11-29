import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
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

  Future<void> register() async {
    setState(() {
      loading = true;
      errorMsg = null;
    });

    final result = await AuthService.register(
      username: userC.text.trim(),
      password: passC.text,
    );

    if (result == "success") {
      
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage()));
    } else {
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
      appBar: AppBar(title: Text("Register")),
      
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.person_add, size: 90, color: Colors.deepPurple),
              SizedBox(height: 20),
              Text("Create Account", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text("Register to continue", style: TextStyle(color: Colors.grey[700])),
              SizedBox(height: 30),

              // Username
              TextField(
                controller: userC,
                decoration: InputDecoration(
                  labelText: "Username",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              SizedBox(height: 16),

              // Password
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

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: loading ? null : register,
                  child: loading ? CircularProgressIndicator(color: Colors.white) : Text("Register", style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),

              SizedBox(height: 24),

              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage()));
                },
                child: Text("have an account? Login", style: TextStyle(color: Colors.deepPurple, decoration: TextDecoration.underline)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
