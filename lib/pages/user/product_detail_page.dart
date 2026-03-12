import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Wajib ditambah
import '../../models/furniture_model.dart';
import '../../models/cart_model.dart';
import '../../services/database_helper.dart';

class ProductDetailPage extends StatefulWidget {
  final Furniture product;

  ProductDetailPage({required this.product});

  @override
  _ProductDetailPageState createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _quantity = 1;

  // Fungsi menambah jumlah (tidak boleh melebihi stok)
  void _increment() {
    if (_quantity < widget.product.stok) {
      setState(() => _quantity++);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Stok tidak mencukupi"), duration: Duration(seconds: 1)),
      );
    }
  }

  // Fungsi mengurangi jumlah (minimal 1)
  void _decrement() {
    if (_quantity > 1) {
      setState(() => _quantity--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // Bagian Gambar Header
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            elevation: 0,
            backgroundColor: Color(0xFF1A1C2E),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black38,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.file(
                File(widget.product.imagePath),
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (ctx, error, stackTrace) => Container(
                  color: Colors.grey[200],
                  child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              ),
            ),
          ),
          
          // Bagian Konten Detail
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.product.nama,
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        "Rp ${widget.product.harga.toStringAsFixed(0)}",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF4A61FF)),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    widget.product.kategori,
                    style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 30),
                  
                  // Row Info Produk
                  Row(
                    children: [
                      _buildInfoBox(Icons.square_foot_rounded, "Material", widget.product.material),
                      SizedBox(width: 40),
                      _buildInfoBox(Icons.inventory_2_rounded, "Stok", "${widget.product.stok} unit"),
                    ],
                  ),
                  
                  SizedBox(height: 35),
                  Text(
                    "Deskripsi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Text(
                    widget.product.deskripsi,
                    style: TextStyle(fontSize: 15, color: Colors.black54, height: 1.6),
                  ),
                  SizedBox(height: 120), // Memberi ruang agar tidak tertutup bottomSheet
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomAction(context),
    );
  }

  Widget _buildInfoBox(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Color(0xFF4A61FF), size: 24),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        )
      ],
    );
  }

  Widget _quantityButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Icon(icon, size: 18, color: Color(0xFF1A1C2E)),
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 15, 20, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: Offset(0, -5))],
      ),
      child: Row(
        children: [
          // PEMILIH JUMLAH
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Color(0xFFF5F6FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _quantityButton(Icons.remove, _decrement),
                SizedBox(width: 15),
                Text(
                  _quantity.toString(),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 15),
                _quantityButton(Icons.add, _increment),
              ],
            ),
          ),
          SizedBox(width: 16),
          
          // TOMBOL KERANJANG
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                // AMBIL USERNAME DARI SESSION LOGIN
                SharedPreferences prefs = await SharedPreferences.getInstance();
                String? currentUsername = prefs.getString('username');

                if (currentUsername != null) {
                  CartItem newItem = CartItem(
                    userId: currentUsername, // Menghubungkan ke user yang sedang login
                    productId: widget.product.id!,
                    nama: widget.product.nama,
                    harga: widget.product.harga,
                    imagePath: widget.product.imagePath,
                    quantity: _quantity,
                  );

                  await DatabaseHelper.instance.addToCart(newItem);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("$_quantity ${widget.product.nama} masuk keranjang"),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                      duration: Duration(seconds: 2),
                    ),
                  );
                } else {
                  // Jika session null, arahkan login (opsional)
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Silakan login terlebih dahulu")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF4A61FF),
                minimumSize: Size(double.infinity, 55),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text(
                "MASUKKAN KERANJANG",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}