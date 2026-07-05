/// Store model.
class Store {
  final String id;
  final String ownerId;
  final String storeName;
  final String? address;
  final String? logoUrl;
  final String paymentUpiId;
  final String? razorpayKeyId;
  final String subscriptionStatus;
  final DateTime createdAt;

  const Store({
    required this.id,
    required this.ownerId,
    required this.storeName,
    this.address,
    this.logoUrl,
    required this.paymentUpiId,
    this.razorpayKeyId,
    this.subscriptionStatus = 'trial',
    required this.createdAt,
  });

  factory Store.fromMap(Map<String, dynamic> map) {
    return Store(
      id: map['\$id'] as String,
      ownerId: map['ownerId'] as String,
      storeName: map['storeName'] as String,
      address: map['address'] as String?,
      logoUrl: map['logoUrl'] as String?,
      paymentUpiId: map['paymentUpiId'] as String,
      razorpayKeyId: map['razorpayKeyId'] as String?,
      subscriptionStatus: map['subscriptionStatus'] as String? ?? 'trial',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'storeName': storeName,
      'address': address,
      'logoUrl': logoUrl,
      'paymentUpiId': paymentUpiId,
      'razorpayKeyId': razorpayKeyId,
      'subscriptionStatus': subscriptionStatus,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Store copyWith({
    String? id,
    String? ownerId,
    String? storeName,
    String? address,
    String? logoUrl,
    String? paymentUpiId,
    String? razorpayKeyId,
    String? subscriptionStatus,
    DateTime? createdAt,
  }) {
    return Store(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      storeName: storeName ?? this.storeName,
      address: address ?? this.address,
      logoUrl: logoUrl ?? this.logoUrl,
      paymentUpiId: paymentUpiId ?? this.paymentUpiId,
      razorpayKeyId: razorpayKeyId ?? this.razorpayKeyId,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isSubscriptionActive => subscriptionStatus == 'active' || subscriptionStatus == 'trial';
}
