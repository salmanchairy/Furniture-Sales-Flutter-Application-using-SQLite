class CartItem {
  final int? id;
  final String userId; // Tambahkan ini
  final int productId;
  final String nama;
  final double harga;
  final String imagePath;
  final int quantity;

  CartItem({
    this.id,
    required this.userId, // Update constructor
    required this.productId,
    required this.nama,
    required this.harga,
    required this.imagePath,
    required this.quantity,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId, // Masukkan ke Map
      'productId': productId,
      'nama': nama,
      'harga': harga,
      'imagePath': imagePath,
      'quantity': quantity,
    };
  }
}