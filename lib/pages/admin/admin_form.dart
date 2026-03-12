import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/furniture_model.dart';
import '../../services/database_helper.dart';

class AdminForm extends StatefulWidget {
  final Furniture? item;
  AdminForm({this.item});

  @override
  _AdminFormState createState() => _AdminFormState();
}

class _AdminFormState extends State<AdminForm> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _desc = TextEditingController();
  final _stock = TextEditingController();
  final _mat = TextEditingController();
  String _kat = 'Ruang Tamu';
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _name.text = widget.item!.nama; _price.text = widget.item!.harga.toString();
      _desc.text = widget.item!.deskripsi; _stock.text = widget.item!.stok.toString();
      _mat.text = widget.item!.material; _kat = widget.item!.kategori;
      _imageFile = File(widget.item!.imagePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? "Add Furniture" : "Edit Furniture")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: () async {
                final res = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (res != null) setState(() => _imageFile = File(res.path));
              },
              child: Container(
                height: 180, width: double.infinity, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
                child: _imageFile == null ? Icon(Icons.add_a_photo, size: 40) : ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.file(_imageFile!, fit: BoxFit.cover)),
              ),
            ),
            TextField(controller: _name, decoration: InputDecoration(labelText: "Product Name")),
            Row(children: [
              Expanded(child: TextField(controller: _price, decoration: InputDecoration(labelText: "Price"), keyboardType: TextInputType.number)),
              SizedBox(width: 15),
              Expanded(child: TextField(controller: _stock, decoration: InputDecoration(labelText: "Stock"), keyboardType: TextInputType.number)),
            ]),
            DropdownButtonFormField<String>(
              value: _kat, items: ['Ruang Tamu', 'Kamar Tidur', 'Dapur', 'Outdoor'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _kat = v!), decoration: InputDecoration(labelText: "Category"),
            ),
            TextField(controller: _mat, decoration: InputDecoration(labelText: "Material")),
            TextField(controller: _desc, decoration: InputDecoration(labelText: "Description"), maxLines: 3),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                String path = widget.item?.imagePath ?? "";
                if (_imageFile != null && _imageFile!.path != widget.item?.imagePath) {
                  final dir = await getApplicationDocumentsDirectory();
                  final saved = await _imageFile!.copy('${dir.path}/img_${DateTime.now().millisecondsSinceEpoch}.jpg');
                  path = saved.path;
                }
                final f = Furniture(id: widget.item?.id, nama: _name.text, harga: double.parse(_price.text), deskripsi: _desc.text, kategori: _kat, stok: int.parse(_stock.text), material: _mat.text, imagePath: path);
                widget.item == null ? await DatabaseHelper.instance.create(f) : await DatabaseHelper.instance.update(f);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 55), backgroundColor: Colors.indigoAccent),
              child: Text("SAVE PRODUCT", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}