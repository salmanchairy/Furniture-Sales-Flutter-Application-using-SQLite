import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/auth/login_page.dart';
import 'pages/user/user_home.dart';
import 'pages/admin/admin_home.dart';

void main() async {
  // Pastikan widget terinisialisasi sebelum cek session
  WidgetsFlutterBinding.ensureInitialized();
  
  SharedPreferences prefs = await SharedPreferences.getInstance();
  
  // Cek apakah ada data 'isLoggedIn' dan apa 'role'-nya
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  String? role = prefs.getString('role');

  Widget rootPage;

  if (isLoggedIn) {
    // Jika sudah login, langsung ke halaman Home sesuai role
    rootPage = (role == 'admin') ? AdminHome() : UserHome();
  } else {
    // Jika belum login, ke halaman Login
    rootPage = LoginPage();
  }

  runApp(MyApp(initialPage: rootPage));
}

class MyApp extends StatelessWidget {
  final Widget initialPage;

  MyApp({required this.initialPage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modern Space',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: initialPage, // Menggunakan halaman hasil pengecekan session
    );
  }
}