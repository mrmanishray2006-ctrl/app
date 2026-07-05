import 'dart:convert';
import 'package:dart_appwrite/dart_appwrite.dart';

/// Cloud Function: createOrder
/// Creates an order from a cart, copies cart items to order items.
Future<dynamic> main(final context) async {
  final client = Client()
      .setEndpoint(context.req.variables['APPWRITE_FUNCTION_API_ENDPOINT'] ?? '')
      .setProject(context.req.variables['APPWRITE_FUNCTION_PROJECT_ID'] ?? '')
      .setKey(context.req.variables['APPWRITE_API_KEY'] ?? '');

  final databases = Databases(client);

  try {
    final payload = jsonDecode(context.req.body);
    final cartId = payload['cartId'];
    final customerId = payload['customerId'];

    // Get cart
    final cart = await databases.getDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'carts',
      documentId: cartId,
    );

    final storeId = cart.data['storeId'];

    // Get store for ownerId
    final stores = await databases.listDocuments(
      databaseId: 'smart_qr_db',
      collectionId: 'stores',
      queries: [Query.equal('storeId', storeId), Query.limit(1)],
    );
    final ownerId = stores.documents.first.data['ownerId'];

    // Create order
    final orderId = ID.unique();
    final order = await databases.createDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'orders',
      documentId: orderId,
      data: {
        'cartId': cartId,
        'customerId': customerId,
        'storeId': storeId,
        'ownerId': ownerId,
        'totalAmount': cart.data['total'],
        'paymentStatus': 'pending',
        'orderStatus': 'placed',
        'receiptUrl': '',
        'createdAt': DateTime.now().toIso8601String(),
      },
      permissions: [
        Permission.read(Role.user(customerId)),
        Permission.read(Role.user(ownerId)),
      ],
    );

    // Get cart items and copy to order items
    final cartItems = await databases.listDocuments(
      databaseId: 'smart_qr_db',
      collectionId: 'cart_items',
      queries: [Query.equal('cartId', cartId)],
    );

    for (final item in cartItems.documents) {
      await databases.createDocument(
        databaseId: 'smart_qr_db',
        collectionId: 'order_items',
        documentId: ID.unique(),
        data: {
          'orderId': orderId,
          'productId': item.data['productId'],
          'productName': item.data['productName'],
          'quantity': item.data['quantity'],
          'unitPrice': item.data['unitPrice'],
          'lineTotal': item.data['lineTotal'],
        },
        permissions: [
          Permission.read(Role.user(customerId)),
          Permission.read(Role.user(ownerId)),
        ],
      );
    }

    // Mark cart as checked out
    await databases.updateDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'carts',
      documentId: cartId,
      data: {'status': 'checked_out'},
    );

    return context.res.json({
      'success': true,
      'orderId': orderId,
      'totalAmount': cart.data['total'],
    });
  } catch (e) {
    context.error('Error creating order: $e');
    return context.res.json({'success': false, 'error': e.toString()}, 500);
  }
}
