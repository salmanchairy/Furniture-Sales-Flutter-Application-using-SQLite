import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_page.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _username = "...";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? "User";
    });
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER DENGAN GRADIENT ---
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1A1C2E), Color(0xFF4A61FF)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
                  ),
                ),
                Positioned(
                  bottom: -50,
                  child: Container(
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Color(0xFF4A61FF),
                      child: Text(
                        _username.isNotEmpty ? _username[0].toUpperCase() : "U",
                        style: TextStyle(fontSize: 50, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 60),
            Text(
              _username,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1A1C2E)),
            ),
            Text("Verified Member", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600, fontSize: 14)),

            SizedBox(height: 30),

            // --- BAGIAN ABOUT APLIKASI (CARD STYLE) ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: Offset(0, 5))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Color(0xFF4A61FF).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                          child: Icon(Icons.auto_awesome, color: Color(0xFF4A61FF), size: 20),
                        ),
                        SizedBox(width: 12),
                        Text("Tentang Modern Space", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 15),
                    Text(
                      "Kami menghadirkan solusi furnitur modern yang menggabungkan estetika dan kenyamanan. Setiap produk dipilih dengan teliti untuk memastikan kualitas terbaik bagi ruang hidup Anda.",
                      style: TextStyle(color: Colors.grey[600], height: 1.6),
                    ),
                    Divider(height: 30),
                    _buildInfoRow(Icons.terminal, "Versi Aplikasi", "1.2.4-stable"),
                    _buildInfoRow(Icons.support_agent, "Bantuan", "support@modernspace.com"),
                  ],
                ),
              ),
            ),

            SizedBox(height: 30),

            // --- TOMBOL KELUAR (STYLE OUTLINED) ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextButton(
                onPressed: () => _showLogoutDialog(),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  minimumSize: Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.power_settings_new),
                    SizedBox(width: 10),
                    Text("KELUAR DARI AKUN", style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey),
              SizedBox(width: 8),
              Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            ],
          ),
          Text(value, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1A1C2E))),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Konfirmasi"),
        content: Text("Sesi Anda akan berakhir. Ingin melanjutkan untuk keluar?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Batal")),
          ElevatedButton(
            onPressed: _logout,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text("Keluar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}