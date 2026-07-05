/// Subscription model.
class Subscription {
  final String id;
  final String ownerId;
  final String planName;
  final double amount;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final bool autoRenew;
  final String? gatewaySubscriptionId;

  const Subscription({
    required this.id,
    required this.ownerId,
    required this.planName,
    required this.amount,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.autoRenew = false,
    this.gatewaySubscriptionId,
  });

  factory Subscription.fromMap(Map<String, dynamic> map) {
    return Subscription(
      id: map['\$id'] as String,
      ownerId: map['ownerId'] as String,
      planName: map['planName'] as String,
      amount: (map['amount'] as num).toDouble(),
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: DateTime.parse(map['endDate'] as String),
      status: map['status'] as String,
      autoRenew: map['autoRenew'] as bool? ?? false,
      gatewaySubscriptionId: map['gatewaySubscriptionId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'planName': planName,
      'amount': amount,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status,
      'autoRenew': autoRenew,
      'gatewaySubscriptionId': gatewaySubscriptionId,
    };
  }

  bool get isActive => status == 'active';
  bool get isExpired => status == 'expired';
  int get daysRemaining => endDate.difference(DateTime.now()).inDays;
  bool get isExpiringSoon => daysRemaining <= 7 && daysRemaining > 0;
}
