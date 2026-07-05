/// Product model.
class Product {
  final String id;
  final String storeId;
  final String ownerId;
  final String name;
  final String sku;
  final String? category;
  final String? description;
  final double price;
  final int stockQty;
  final double taxPercent;
  final double discountPercent;
  final String? imageUrl;
  final String? qrCodeValue;
  final String? qrCodeUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.storeId,
    required this.ownerId,
    required this.name,
    required this.sku,
    this.category,
    this.description,
    required this.price,
    required this.stockQty,
    this.taxPercent = 0,
    this.discountPercent = 0,
    this.imageUrl,
    this.qrCodeValue,
    this.qrCodeUrl,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['\$id'] as String,
      storeId: map['storeId'] as String,
      ownerId: map['ownerId'] as String,
      name: map['name'] as String,
      sku: map['sku'] as String,
      category: map['category'] as String?,
      description: map['description'] as String?,
      price: (map['price'] as num).toDouble(),
      stockQty: (map['stockQty'] as num).toInt(),
      taxPercent: (map['taxPercent'] as num?)?.toDouble() ?? 0,
      discountPercent: (map['discountPercent'] as num?)?.toDouble() ?? 0,
      imageUrl: map['imageUrl'] as String?,
      qrCodeValue: map['qrCodeValue'] as String?,
      qrCodeUrl: map['qrCodeUrl'] as String?,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'storeId': storeId,
      'ownerId': ownerId,
      'name': name,
      'sku': sku,
      'category': category,
      'description': description,
      'price': price,
      'stockQty': stockQty,
      'taxPercent': taxPercent,
      'discountPercent': discountPercent,
      'imageUrl': imageUrl,
      'qrCodeValue': qrCodeValue,
      'qrCodeUrl': qrCodeUrl,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? storeId,
    String? ownerId,
    String? name,
    String? sku,
    String? category,
    String? description,
    double? price,
    int? stockQty,
    double? taxPercent,
    double? discountPercent,
    String? imageUrl,
    String? qrCodeValue,
    String? qrCodeUrl,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      stockQty: stockQty ?? this.stockQty,
      taxPercent: taxPercent ?? this.taxPercent,
      discountPercent: discountPercent ?? this.discountPercent,
      imageUrl: imageUrl ?? this.imageUrl,
      qrCodeValue: qrCodeValue ?? this.qrCodeValue,
      qrCodeUrl: qrCodeUrl ?? this.qrCodeUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Check if stock is low.
  bool get isLowStock => stockQty <= 10;

  /// Calculate effective price after discount.
  double get effectivePrice => price * (1 - discountPercent / 100);

  /// Calculate tax amount.
  double get taxAmount => effectivePrice * (taxPercent / 100);

  /// Final price including tax.
  double get finalPrice => effectivePrice + taxAmount;
}
