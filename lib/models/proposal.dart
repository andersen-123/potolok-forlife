class Proposal {
  final int? id;
  final String objectName;
  final String customerName;
  final String customerPhone;
  final double area;
  final double pricePerMeter;
  final double totalAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Proposal({
    this.id,
    required this.objectName,
    required this.customerName,
    required this.customerPhone,
    required this.area,
    required this.pricePerMeter,
    required this.totalAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'object_name': objectName,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'area': area,
      'price_per_meter': pricePerMeter,
      'total_amount': totalAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Proposal.fromMap(Map<String, dynamic> map) {
    return Proposal(
      id: map['id']?.toInt(),
      objectName: map['object_name'] ?? '',
      customerName: map['customer_name'] ?? '',
      customerPhone: map['customer_phone'] ?? '',
      area: (map['area'] ?? 0.0).toDouble(),
      pricePerMeter: (map['price_per_meter'] ?? 0.0).toDouble(),
      totalAmount: (map['total_amount'] ?? 0.0).toDouble(),
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Proposal copyWith({
    int? id,
    String? objectName,
    String? customerName,
    String? customerPhone,
    double? area,
    double? pricePerMeter,
    double? totalAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Proposal(
      id: id ?? this.id,
      objectName: objectName ?? this.objectName,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      area: area ?? this.area,
      pricePerMeter: pricePerMeter ?? this.pricePerMeter,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Proposal{id: $id, objectName: $objectName, customerName: $customerName, area: $area, pricePerMeter: $pricePerMeter, totalAmount: $totalAmount}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Proposal &&
        other.id == id &&
        other.objectName == objectName &&
        other.customerName == customerName &&
        other.customerPhone == customerPhone &&
        other.area == area &&
        other.pricePerMeter == pricePerMeter &&
        other.totalAmount == totalAmount;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        objectName.hashCode ^
        customerName.hashCode ^
        customerPhone.hashCode ^
        area.hashCode ^
        pricePerMeter.hashCode ^
        totalAmount.hashCode;
  }
}
