class Measurement {
  final String type;
  // Common
  final double? length;
  final double? shoulder;
  final double? chest;
  final double? waist;
  final double? hip;
  final double? neck;
  // Pant / Salwar
  final double? thigh;
  final double? knee;
  final double? bottom;
  final double? crotch;
  // Shirt / Kurta / Coat / Sherwani
  final double? sleeveLength;
  final double? bicep;
  final double? collar;
  final double? cuff;
  // Coat / Sherwani
  final double? armhole;
  final double? crossBack;
  // Jacket
  final double? sleeve;
  // Kurta
  final double? slits;
  // Lehenga
  final double? skirtLength;
  final double? skirtWaist;
  final double? skirtHip;
  // Lehenga / Saree (Blouse)
  final double? blouseLength;
  final double? blouseChest;
  final double? blouseUnderbust;
  final double? blouseShoulder;
  final double? blouseSleeve;
  // Saree (Petticoat)
  final double? petticoatLength;
  final double? petticoatWaist;

  final String notes;

  const Measurement({
    required this.type,
    this.length,
    this.shoulder,
    this.chest,
    this.waist,
    this.hip,
    this.neck,
    this.thigh,
    this.knee,
    this.bottom,
    this.crotch,
    this.sleeveLength,
    this.bicep,
    this.collar,
    this.cuff,
    this.armhole,
    this.crossBack,
    this.sleeve,
    this.slits,
    this.skirtLength,
    this.skirtWaist,
    this.skirtHip,
    this.blouseLength,
    this.blouseChest,
    this.blouseUnderbust,
    this.blouseShoulder,
    this.blouseSleeve,
    this.petticoatLength,
    this.petticoatWaist,
    this.notes = '',
  });

  factory Measurement.fromJson(Map<String, dynamic> json) => Measurement(
        type: json['type'] as String,
        length: (json['length'] as num?)?.toDouble(),
        shoulder: (json['shoulder'] as num?)?.toDouble(),
        chest: (json['chest'] as num?)?.toDouble(),
        waist: (json['waist'] as num?)?.toDouble(),
        hip: (json['hip'] as num?)?.toDouble(),
        neck: (json['neck'] as num?)?.toDouble(),
        thigh: (json['thigh'] as num?)?.toDouble(),
        knee: (json['knee'] as num?)?.toDouble(),
        bottom: (json['bottom'] as num?)?.toDouble(),
        crotch: (json['crotch'] as num?)?.toDouble(),
        sleeveLength: (json['sleeveLength'] as num?)?.toDouble(),
        bicep: (json['bicep'] as num?)?.toDouble(),
        collar: (json['collar'] as num?)?.toDouble(),
        cuff: (json['cuff'] as num?)?.toDouble(),
        armhole: (json['armhole'] as num?)?.toDouble(),
        crossBack: (json['crossBack'] as num?)?.toDouble(),
        sleeve: (json['sleeve'] as num?)?.toDouble(),
        slits: (json['slits'] as num?)?.toDouble(),
        skirtLength: (json['skirtLength'] as num?)?.toDouble(),
        skirtWaist: (json['skirtWaist'] as num?)?.toDouble(),
        skirtHip: (json['skirtHip'] as num?)?.toDouble(),
        blouseLength: (json['blouseLength'] as num?)?.toDouble(),
        blouseChest: (json['blouseChest'] as num?)?.toDouble(),
        blouseUnderbust: (json['blouseUnderbust'] as num?)?.toDouble(),
        blouseShoulder: (json['blouseShoulder'] as num?)?.toDouble(),
        blouseSleeve: (json['blouseSleeve'] as num?)?.toDouble(),
        petticoatLength: (json['petticoatLength'] as num?)?.toDouble(),
        petticoatWaist: (json['petticoatWaist'] as num?)?.toDouble(),
        notes: json['notes'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'type': type,
        if (length != null) 'length': length,
        if (shoulder != null) 'shoulder': shoulder,
        if (chest != null) 'chest': chest,
        if (waist != null) 'waist': waist,
        if (hip != null) 'hip': hip,
        if (neck != null) 'neck': neck,
        if (thigh != null) 'thigh': thigh,
        if (knee != null) 'knee': knee,
        if (bottom != null) 'bottom': bottom,
        if (crotch != null) 'crotch': crotch,
        if (sleeveLength != null) 'sleeveLength': sleeveLength,
        if (bicep != null) 'bicep': bicep,
        if (collar != null) 'collar': collar,
        if (cuff != null) 'cuff': cuff,
        if (armhole != null) 'armhole': armhole,
        if (crossBack != null) 'crossBack': crossBack,
        if (sleeve != null) 'sleeve': sleeve,
        if (slits != null) 'slits': slits,
        if (skirtLength != null) 'skirtLength': skirtLength,
        if (skirtWaist != null) 'skirtWaist': skirtWaist,
        if (skirtHip != null) 'skirtHip': skirtHip,
        if (blouseLength != null) 'blouseLength': blouseLength,
        if (blouseChest != null) 'blouseChest': blouseChest,
        if (blouseUnderbust != null) 'blouseUnderbust': blouseUnderbust,
        if (blouseShoulder != null) 'blouseShoulder': blouseShoulder,
        if (blouseSleeve != null) 'blouseSleeve': blouseSleeve,
        if (petticoatLength != null) 'petticoatLength': petticoatLength,
        if (petticoatWaist != null) 'petticoatWaist': petticoatWaist,
        'notes': notes,
      };

  /// All possible field keys used across all garment types.
  static const List<String> fields = [
    'length',
    'shoulder',
    'chest',
    'waist',
    'hip',
    'neck',
    'thigh',
    'knee',
    'bottom',
    'crotch',
    'sleeveLength',
    'bicep',
    'collar',
    'cuff',
    'armhole',
    'crossBack',
    'sleeve',
    'slits',
    'skirtLength',
    'skirtWaist',
    'skirtHip',
    'blouseLength',
    'blouseChest',
    'blouseUnderbust',
    'blouseShoulder',
    'blouseSleeve',
    'petticoatLength',
    'petticoatWaist',
  ];

  /// Human-readable labels for each field key.
  static const Map<String, String> fieldLabels = {
    'length': 'Length',
    'shoulder': 'Shoulder',
    'chest': 'Chest',
    'waist': 'Waist',
    'hip': 'Hip',
    'neck': 'Neck',
    'thigh': 'Thigh',
    'knee': 'Knee',
    'bottom': 'Bottom',
    'crotch': 'Crotch',
    'sleeveLength': 'Sleeve Length',
    'bicep': 'Bicep',
    'collar': 'Collar',
    'cuff': 'Cuff',
    'armhole': 'Armhole',
    'crossBack': 'Cross Back',
    'sleeve': 'Sleeve',
    'slits': 'Slits',
    'skirtLength': 'Skirt Length',
    'skirtWaist': 'Skirt Waist',
    'skirtHip': 'Skirt Hip',
    'blouseLength': 'Blouse Length',
    'blouseChest': 'Blouse Chest',
    'blouseUnderbust': 'Blouse Underbust',
    'blouseShoulder': 'Blouse Shoulder',
    'blouseSleeve': 'Blouse Sleeve',
    'petticoatLength': 'Petticoat Length',
    'petticoatWaist': 'Petticoat Waist',
  };

  static const Map<String, List<String>> fieldsForType = {
    'pant': ['length', 'waist', 'hip', 'thigh', 'knee', 'bottom', 'crotch'],
    'shirt': ['length', 'shoulder', 'chest', 'waist', 'sleeveLength', 'bicep', 'collar', 'cuff'],
    'coat': ['length', 'shoulder', 'chest', 'waist', 'hip', 'sleeveLength', 'armhole', 'crossBack'],
    'sherwani': ['length', 'shoulder', 'chest', 'waist', 'hip', 'sleeveLength', 'armhole', 'crossBack'],
    'jacket': ['length', 'shoulder', 'chest', 'waist', 'sleeve', 'neck'],
    'kurta': ['length', 'shoulder', 'chest', 'waist', 'hip', 'sleeveLength', 'collar', 'slits'],
    'salwar': ['length', 'waist', 'hip', 'crotch', 'bottom'],
    'lehenga': ['skirtLength', 'skirtWaist', 'skirtHip', 'blouseLength', 'blouseChest', 'blouseUnderbust', 'blouseShoulder', 'blouseSleeve'],
    'saree': ['blouseLength', 'blouseChest', 'blouseUnderbust', 'blouseShoulder', 'blouseSleeve', 'petticoatLength', 'petticoatWaist'],
  };

  static const List<String> validTypes = [
    'pant',
    'shirt',
    'coat',
    'jacket',
    'kurta',
    'salwar',
    'sherwani',
    'lehenga',
    'saree',
    'other',
  ];

  /// Helper to get a field value by its key name.
  double? getField(String key) {
    switch (key) {
      case 'length': return length;
      case 'shoulder': return shoulder;
      case 'chest': return chest;
      case 'waist': return waist;
      case 'hip': return hip;
      case 'neck': return neck;
      case 'thigh': return thigh;
      case 'knee': return knee;
      case 'bottom': return bottom;
      case 'crotch': return crotch;
      case 'sleeveLength': return sleeveLength;
      case 'bicep': return bicep;
      case 'collar': return collar;
      case 'cuff': return cuff;
      case 'armhole': return armhole;
      case 'crossBack': return crossBack;
      case 'sleeve': return sleeve;
      case 'slits': return slits;
      case 'skirtLength': return skirtLength;
      case 'skirtWaist': return skirtWaist;
      case 'skirtHip': return skirtHip;
      case 'blouseLength': return blouseLength;
      case 'blouseChest': return blouseChest;
      case 'blouseUnderbust': return blouseUnderbust;
      case 'blouseShoulder': return blouseShoulder;
      case 'blouseSleeve': return blouseSleeve;
      case 'petticoatLength': return petticoatLength;
      case 'petticoatWaist': return petticoatWaist;
      default: return null;
    }
  }
}

class Customer {
  final String id;
  final String name;
  final String phone;
  final String notes;
  final List<Measurement> measurements;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.notes = '',
    this.measurements = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        notes: json['notes'] as String? ?? '',
        measurements: (json['measurements'] as List<dynamic>? ?? [])
            .map((m) => Measurement.fromJson(m as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
