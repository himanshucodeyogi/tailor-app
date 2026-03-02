class Shop {
  final String id;
  final String shopName;
  final String shopCode;

  Shop({required this.id, required this.shopName, required this.shopCode});

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'] as String,
      shopName: json['shopName'] as String,
      shopCode: json['shopCode'] as String,
    );
  }
}
