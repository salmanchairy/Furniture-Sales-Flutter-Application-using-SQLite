import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Tambahkan ini
import '../../models/furniture_model.dart';
import '../../services/database_helper.dart';
import '../auth/login_page.dart';
import 'product_detail_page.dart';
import 'cart_page.dart';    // Pastikan import ini ada
import 'profile_page.dart'; // Hubungkan ke file ProfilePage yang baru dibuat

class UserHome extends StatefulWidget {
  @override
  _UserHomeState createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  int _currentIndex = 0;
  String _searchQuery = "";
  String _selectedCategory = "Semua";

  final List<String> _categories = ["Semua", "Ruang Tamu", "Kamar Tidur", "Dapur", "Outdoor"];

  // FUNGSI LOGOUT YANG BENAR (MENGHAPUS SESSION)
  Future<void> _handleLogout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Hapus username, role, dll
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (_) => LoginPage()), 
      (route) => false
    );
  }

  @override
  Widget build(BuildContext context) {
    // List halaman sesuai dengan urutan BottomNavigationBar
    final List<Widget> _pages = [
      _buildHomeContent(),
      CartPage(),
      ProfilePage(), // Masukkan ProfilePage di sini
    ];

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: _currentIndex == 0 // AppBar hanya muncul di Home
          ? AppBar(
              elevation: 0,
              backgroundColor: Color(0xFF1A1C2E),
              title: Text("Modern Space", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              actions: [
                IconButton(
                  icon: Icon(Icons.logout_rounded, color: Colors.white),
                  onPressed: () => _showLogoutDialog(),
                )
              ],
            )
          : null, // Halaman Cart dan Profile biasanya punya AppBar sendiri di dalam filenya
      
      body: _pages[_currentIndex],
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Color(0xFF4A61FF),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  // --- WIDGET CONTENT HOME ---
  Widget _buildHomeContent() {
    return Column(
      children: [
        // Search Bar
        Container(
          padding: EdgeInsets.all(15),
          color: Color(0xFF1A1C2E),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            decoration: InputDecoration(
              hintText: "Cari furniture impian...",
              hintStyle: TextStyle(color: Colors.white54),
              prefixIcon: Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: Color(0xFF25283D),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
            style: TextStyle(color: Colors.white),
          ),
        ),

        // Kategori Horizontal
        Container(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            itemBuilder: (ctx, i) {
              bool isSelected = _selectedCategory == _categories[i];
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = _categories[i]),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 5),
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? Color(0xFF4A61FF) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isSelected ? [BoxShadow(color: Color(0xFF4A61FF).withOpacity(0.3), blurRadius: 8)] : [],
                    border: Border.all(color: isSelected ? Color(0xFF4A61FF) : Colors.grey.shade300),
                  ),
                  child: Center(
                    child: Text(
                      _categories[i],
                      style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Grid Produk
        Expanded(
          child: FutureBuilder<List<Furniture>>(
            future: DatabaseHelper.instance.readAll(),
            builder: (ctx, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.isEmpty) return Center(child: Text("Belum ada produk"));
              
              var filteredData = snapshot.data!.where((f) {
                bool matchesSearch = f.nama.toLowerCase().contains(_searchQuery);
                bool matchesCat = _selectedCategory == "Semua" || f.kategori == _selectedCategory;
                return matchesSearch && matchesCat;
              }).toList();

              if (filteredData.isEmpty) return Center(child: Text("Produk tidak ditemukan"));

              return GridView.builder(
                padding: EdgeInsets.all(15),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, 
                  childAspectRatio: 0.72, 
                  crossAxisSpacing: 15, 
                  mainAxisSpacing: 15
                ),
                itemCount: filteredData.length,
                itemBuilder: (ctx, i) {
                  final product = filteredData[i];
                  return _buildProductCard(product);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(Furniture product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProductDetailPage(product: product)),
        ).then((_) => setState(() {})); // Refresh jika ada perubahan setelah kembali
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      image: DecorationImage(
                        image: FileImage(File(product.imagePath)), 
                        fit: BoxFit.cover
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10, left: 10,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
                      child: Text(product.kategori, style: TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.nama, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  SizedBox(height: 4),
                  Text("Rp ${product.harga.toStringAsFixed(0)}", style: TextStyle(color: Color(0xFF4A61FF), fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Stok: ${product.stok}", style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Icon(Icons.add_circle, color: Color(0xFF4A61FF), size: 22),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Logout"),
        content: Text("Yakin ingin keluar?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Batal")),
          TextButton(onPressed: _handleLogout, child: Text("Keluar", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}