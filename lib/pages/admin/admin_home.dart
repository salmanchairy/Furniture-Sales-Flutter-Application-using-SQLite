import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/furniture_model.dart';
import '../../services/database_helper.dart';
import '../auth/login_page.dart';
import 'admin_form.dart';

class AdminHome extends StatefulWidget {
  @override
  _AdminHomeState createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  List<Furniture> _items = [];

  @override
  void initState() { super.initState(); _refresh(); }

  void _refresh() async {
    final data = await DatabaseHelper.instance.readAll();
    setState(() => _items = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Inventory Admin"), backgroundColor: Color(0xFF1A1C2E), foregroundColor: Colors.white,
        actions: [IconButton(icon: Icon(Icons.logout), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage())))],
      ),
      body: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (ctx, i) => Card(
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(_items[i].imagePath), width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(Icons.image))),
            title: Text(_items[i].nama, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Stock: ${_items[i].stok} | ${_items[i].kategori}"),
            trailing: IconButton(icon: Icon(Icons.delete, color: Colors.redAccent), onPressed: () async {
              await DatabaseHelper.instance.delete(_items[i].id!); _refresh();
            }),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => AdminForm(item: _items[i])));
              _refresh();
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => AdminForm()));
          _refresh();
        },
        backgroundColor: Colors.indigoAccent, child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}