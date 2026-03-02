class InventoryItem {
  final String id;
  final String itemName;
  final int quantity;
  final String unit;
  final int lowStockThreshold;
  final bool isLowStock;

  const InventoryItem({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.lowStockThreshold,
    required this.isLowStock,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
        id: json['id'] as String,
        itemName: json['itemName'] as String,
        quantity: json['quantity'] as int,
        unit: json['unit'] as String,
        lowStockThreshold: json['lowStockThreshold'] as int,
        isLowStock: json['isLowStock'] as bool,
      );
}
