class CuttingMaster {
  final String id;
  final String username;
  final String name;
  final DateTime? createdAt;

  const CuttingMaster({
    required this.id,
    required this.username,
    required this.name,
    this.createdAt,
  });

  factory CuttingMaster.fromJson(Map<String, dynamic> json) => CuttingMaster(
        id: json['id'] as String,
        username: json['username'] as String,
        name: json['name'] as String,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
}
