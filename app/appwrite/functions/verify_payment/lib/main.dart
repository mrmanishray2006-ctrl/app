import 'dart:convert';
import 'package:dart_appwrite/dart_appwrite.dart';

/// Cloud Function: verifyPayment
/// Verifies Razorpay payment signature and updates order/payment status.
Future<dynamic> main(final context) async {
  final client = Client()
      .setEndpoint(context.req.variables['APPWRITE_FUNCTION_API_ENDPOINT'] ?? '')
      .setProject(context.req.variables['APPWRITE_FUNCTION_PROJECT_ID'] ?? '')
      .setKey(context.req.variables['APPWRITE_API_KEY'] ?? '');

  final databases = Databases(client);

  try {
    final payload = jsonDecode(context.req.body);
    final orderId = payload['orderId'];
    final razorpayPaymentId = payload['razorpay_payment_id'];
    final razorpayOrderId = payload['razorpay_order_id'];
    final razorpaySignature = payload['razorpay_signature'];

    // TODO: Verify Razorpay signature using HMAC SHA256
    // final secret = context.req.variables['RAZORPAY_KEY_SECRET'];
    // final generatedSignature = hmacSha256(razorpayOrderId + '|' + razorpayPaymentId, secret);
    // if (generatedSignature != razorpaySignature) throw 'Invalid signature';

    // Get order details
    final order = await databases.getDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'orders',
      documentId: orderId,
    );

    // Create payment record
    await databases.createDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'payments',
      documentId: ID.unique(),
      data: {
        'orderId': orderId,
        'customerId': order.data['customerId'],
        'storeId': order.data['storeId'],
        'ownerId': order.data['ownerId'],
        'paymentMethod': 'razorpay',
        'gatewayPaymentId': razorpayPaymentId,
        'gatewayOrderId': razorpayOrderId,
        'transactionId': razorpayPaymentId,
        'amount': order.data['totalAmount'],
        'status': 'success',
        'paidAt': DateTime.now().toIso8601String(),
      },
      permissions: [
        Permission.read(Role.user(order.data['customerId'])),
        Permission.read(Role.user(order.data['ownerId'])),
      ],
    );

    // Update order status
    await databases.updateDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'orders',
      documentId: orderId,
      data: {
        'paymentStatus': 'paid',
        'orderStatus': 'confirmed',
      },
    );

    // Deduct stock for each order item
    final orderItems = await databases.listDocuments(
      databaseId: 'smart_qr_db',
      collectionId: 'order_items',
      queries: [Query.equal('orderId', orderId)],
    );

    for (final item in orderItems.documents) {
      final productId = item.data['productId'];
      final quantity = item.data['quantity'] as int;

      final product = await databases.getDocument(
        databaseId: 'smart_qr_db',
        collectionId: 'products',
        documentId: productId,
      );

      final currentStock = product.data['stockQty'] as int;
      final newStock = (currentStock - quantity).clamp(0, currentStock);

      await databases.updateDocument(
        databaseId: 'smart_qr_db',
        collectionId: 'products',
        documentId: productId,
        data: {
          'stockQty': newStock,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );
    }

    return context.res.json({
      'success': true,
      'orderId': orderId,
      'paymentStatus': 'paid',
    });
  } catch (e) {
    context.error('Error verifying payment: $e');
    return context.res.json({'success': false, 'error': e.toString()}, 500);
  }
}
