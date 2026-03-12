class Furniture {
  final int? id;
  final String nama;
  final double harga;
  final String deskripsi;
  final String kategori;
  final int stok;
  final String material;
  final String imagePath;

  Furniture({
    this.id, required this.nama, required this.harga, 
    required this.deskripsi, required this.kategori,
    required this.stok, required this.material, required this.imagePath,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'nama': nama, 'harga': harga, 'deskripsi': deskripsi,
    'kategori': kategori, 'stok': stok, 'material': material, 'imagePath': imagePath,
  };

  factory Furniture.fromMap(Map<String, dynamic> map) => Furniture(
    id: map['id'],
    nama: map['nama'],
    harga: map['harga'],
    deskripsi: map['deskripsi'],
    kategori: map['kategori'],
    stok: map['stok'],
    material: map['material'],
    imagePath: map['imagePath'],
  );
}