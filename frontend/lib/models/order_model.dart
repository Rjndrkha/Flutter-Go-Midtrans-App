class OrderModel {
  final int id;
  final int totalHarga;
  final String statusBayar;
  final String snapToken;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.totalHarga,
    required this.statusBayar,
    required this.snapToken,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['ID'] ?? 0,
      totalHarga: json['total_harga'] ?? 0,
      statusBayar: json['status_bayar'] ?? 'pending',
      snapToken: json['snap_token'] ?? "",
      // Pastikan key 'Items' sesuai dengan JSON dari Go (case-sensitive)
      items:
          (json['Items'] as List?)
              ?.map((item) => OrderItemModel.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class OrderItemModel {
  final int qty;
  final int harga;
  final String productName;
  final String productImage;

  OrderItemModel({
    required this.qty,
    required this.harga,
    required this.productName,
    required this.productImage,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final productData = json['product'] ?? {};

    return OrderItemModel(
      qty: json['qty'] ?? 0,
      harga: json['harga'] ?? 0,
      productName: productData['name'] ?? "Produk Tidak Dikenal",
      productImage: productData['image'] ?? "",
    );
  }
}
