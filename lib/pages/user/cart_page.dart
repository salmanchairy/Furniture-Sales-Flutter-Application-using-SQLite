import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Tambahkan ini
import '../../models/cart_model.dart';
import '../../services/database_helper.dart';

class CartPage extends StatefulWidget {
  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> _cartItems = [];
  double _totalPrice = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCartData();
  }

  // Fungsi mengambil data berdasarkan User yang sedang login
  Future<void> _loadCartData() async {
    try {
      setState(() => _isLoading = true);
      
      // Ambil username dari SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? currentUsername = prefs.getString('username');

      if (currentUsername != null) {
        // Ambil data keranjang khusus user ini
        final data = await DatabaseHelper.instance.getCartItems(currentUsername);
        
        double total = 0;
        for (var item in data) {
          total += (item.harga * item.quantity);
        }
        
        setState(() {
          _cartItems = data;
          _totalPrice = total;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("Error loading cart: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeItem(int id) async {
    await DatabaseHelper.instance.deleteCartItem(id);
    _loadCartData(); 
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Produk dihapus"), 
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text("Keranjang Saya", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xFF4A61FF)))
          : _cartItems.isEmpty
              ? _buildEmptyCart()
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.all(20),
                        itemCount: _cartItems.length,
                        itemBuilder: (ctx, i) => _buildCartCard(_cartItems[i]),
                      ),
                    ),
                    _buildCheckoutSection(),
                  ],
                ),
    );
  }

  // ... (Widget _buildEmptyCart dan _buildCartCard tetap sama seperti sebelumnya)
  
  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
          SizedBox(height: 20),
          Text("Keranjang Anda kosong", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildCartCard(CartItem item) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(File(item.imagePath), width: 70, height: 70, fit: BoxFit.cover),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nama, style: TextStyle(fontWeight: FontWeight.bold)),
                Text("Rp ${item.harga.toStringAsFixed(0)}", style: TextStyle(color: Color(0xFF4A61FF))),
                Text("Jumlah: ${item.quantity}", style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _removeItem(item.id!),
          )
        ],
      ),
    );
  }

  Widget _buildCheckoutSection() {
    return Container(
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, -10))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total Bayar", style: TextStyle(fontSize: 16, color: Colors.grey)),
              Text("Rp ${_totalPrice.toStringAsFixed(0)}", 
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1C2E))),
            ],
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              if (_cartItems.isEmpty) return;

              // Tampilkan dialog konfirmasi
              bool confirm = await showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text("Konfirmasi Checkout"),
                  content: Text("Apakah Anda yakin ingin membeli semua item ini?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text("Batal")),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text("Ya, Beli")),
                  ],
                ),
              );

              if (confirm) {
                setState(() => _isLoading = true);
                
                // Jalankan fungsi checkout
                bool success = await DatabaseHelper.instance.checkout(_cartItems);

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Checkout Berhasil! Stok telah diperbarui."), backgroundColor: Colors.green)
                  );
                  _loadCartData(); // Refresh tampilan (akan jadi kosong)
                } else {
                  setState(() => _isLoading = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Gagal Checkout. Periksa stok produk!"), backgroundColor: Colors.red)
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF4A61FF),
              minimumSize: Size(double.infinity, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: Text("CHECKOUT SEKARANG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}