class Position {
  final int? id;
  final int proposalId;
  final String name;
  final String category;
  final double quantity;
  final double price;
  final double total;
  final String unit;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  Position({
    this.id,
    required this.proposalId,
    required this.name,
    required this.category,
    required this.quantity,
    required this.price,
    required this.total,
    required this.unit,
    this.description,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'proposal_id': proposalId,
      'name': name,
      'category': category,
      'quantity': quantity,
      'price': price,
      'total': total,
      'unit': unit,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Position.fromMap(Map<String, dynamic> map) {
    return Position(
      id: map['id']?.toInt(),
      proposalId: (map['proposal_id'] ?? 0).toInt(),
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      quantity: (map['quantity'] ?? 0.0).toDouble(),
      price: (map['price'] ?? 0.0).toDouble(),
      total: (map['total'] ?? 0.0).toDouble(),
      unit: map['unit'] ?? 'шт',
      description: map['description'],
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Position copyWith({
    int? id,
    int? proposalId,
    String? name,
    String? category,
    double? quantity,
    double? price,
    double? total,
    String? unit,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Position(
      id: id ?? this.id,
      proposalId: proposalId ?? this.proposalId,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      total: total ?? this.total,
      unit: unit ?? this.unit,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Position{id: $id, proposalId: $proposalId, name: $name, quantity: $quantity, price: $price, total: $total}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position &&
        other.id == id &&
        other.proposalId == proposalId &&
        other.name == name &&
        other.category == category &&
        other.quantity == quantity &&
        other.price == price &&
        other.total == total &&
        other.unit == unit &&
        other.description == description;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        proposalId.hashCode ^
        name.hashCode ^
        category.hashCode ^
        quantity.hashCode ^
        price.hashCode ^
        total.hashCode ^
        unit.hashCode ^
        description.hashCode;
  }
}
