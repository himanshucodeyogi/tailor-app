class OrderTailorRef {
  final String id;
  final String name;

  const OrderTailorRef({required this.id, required this.name});

  factory OrderTailorRef.fromJson(Map<String, dynamic> json) =>
      OrderTailorRef(
        id: json['id'] as String,
        name: json['name'] as String,
      );
}

class OrderCustomerRef {
  final String id;
  final String name;
  final String phone;

  const OrderCustomerRef({
    required this.id,
    required this.name,
    required this.phone,
  });

  factory OrderCustomerRef.fromJson(Map<String, dynamic> json) =>
      OrderCustomerRef(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
      );
}

class Order {
  final String id;
  final String orderNumber;
  final String garmentType;
  final String description;
  final String status;
  final int statusIndex;
  final double price;
  final double advancePaid;
  final double balanceDue;
  final DateTime? dueDate;
  final bool isActive;
  final DateTime createdAt;
  final String? readyPhotoUrl;
  final bool pendingApproval;
  final String? pendingReadyPhoto;
  final String cuttingStatus;
  final OrderCustomerRef? customer;
  final OrderTailorRef? assignedCuttingMaster;
  final OrderTailorRef? assignedTailor;

  static const List<String> statuses = [
    'Order Placed',
    'Cutting',
    'In Stitching',
    'Final Touches',
    'Ready for Pickup',
  ];

  static const List<String> garmentTypes = ['Suit', 'Shirt', 'Kurta', 'Other'];

  const Order({
    required this.id,
    required this.orderNumber,
    required this.garmentType,
    this.description = '',
    required this.status,
    required this.statusIndex,
    required this.price,
    required this.advancePaid,
    required this.balanceDue,
    this.dueDate,
    this.isActive = true,
    required this.createdAt,
    this.readyPhotoUrl,
    this.pendingApproval = false,
    this.pendingReadyPhoto,
    this.cuttingStatus = 'Pending',
    this.customer,
    this.assignedCuttingMaster,
    this.assignedTailor,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        orderNumber: json['orderNumber'] as String,
        garmentType: json['garmentType'] as String,
        description: json['description'] as String? ?? '',
        status: json['status'] as String,
        statusIndex: json['statusIndex'] as int,
        price: (json['price'] as num).toDouble(),
        advancePaid: (json['advancePaid'] as num).toDouble(),
        balanceDue: (json['balanceDue'] as num).toDouble(),
        dueDate: json['dueDate'] != null
            ? DateTime.parse(json['dueDate'] as String)
            : null,
        isActive: json['isActive'] as bool? ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
        readyPhotoUrl: json['readyPhotoUrl'] as String?,
        pendingApproval: json['pendingApproval'] as bool? ?? false,
        pendingReadyPhoto: json['pendingReadyPhoto'] as String?,
        cuttingStatus: json['cuttingStatus'] as String? ?? 'Pending',
        customer: json['customer'] != null
            ? OrderCustomerRef.fromJson(
                json['customer'] as Map<String, dynamic>)
            : null,
        assignedCuttingMaster: json['assignedCuttingMaster'] != null
            ? OrderTailorRef.fromJson(
                json['assignedCuttingMaster'] as Map<String, dynamic>)
            : null,
        assignedTailor: json['assignedTailor'] != null
            ? OrderTailorRef.fromJson(
                json['assignedTailor'] as Map<String, dynamic>)
            : null,
      );
}
