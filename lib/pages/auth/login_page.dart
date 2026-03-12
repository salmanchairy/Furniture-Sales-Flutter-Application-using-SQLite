import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Tambahkan ini
import '../../services/database_helper.dart';
import '../admin/admin_home.dart';
import '../user/user_home.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _user = TextEditingController();
  final _pass = TextEditingController();

  // FUNGSI UNTUK MENYIMPAN SESSION LOGIN
  Future<void> _saveSession(String username, String role) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
    await prefs.setString('role', role);
    await prefs.setBool('isLoggedIn', true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A1C2E),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              Icon(Icons.chair_rounded, size: 80, color: Colors.indigoAccent),
              SizedBox(height: 10),
              Text("MODERN SPACE", 
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              SizedBox(height: 40),
              _inputField("Username", _user, false),
              SizedBox(height: 15),
              _inputField("Password", _pass, true),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: () async {
                  final res = await DatabaseHelper.instance.login(_user.text, _pass.text);
                  
                  if (res != null) {
                    // 1. SIMPAN SESSION SEBELUM PINDAH HALAMAN
                    String loggedUsername = res['username'];
                    String loggedRole = res['role'];
                    await _saveSession(loggedUsername, loggedRole);

                    // 2. NAVIGASI KE HALAMAN YANG SESUAI
                    Navigator.pushReplacement(
                      context, 
                      MaterialPageRoute(
                        builder: (_) => loggedRole == 'admin' ? AdminHome() : UserHome()
                      )
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Login Gagal! Periksa kembali username/password."))
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigoAccent, 
                  minimumSize: Size(double.infinity, 55), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: Text("SIGN IN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterPage())), 
                child: Text("Don't have an account? Register", style: TextStyle(color: Colors.indigoAccent))
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField(String hint, TextEditingController ctrl, bool obs) {
    return TextField(
      controller: ctrl, 
      obscureText: obs, 
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint, 
        hintStyle: TextStyle(color: Colors.white54), 
        filled: true, 
        fillColor: Color(0xFF25283D), 
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)
      ),
    );
  }
}