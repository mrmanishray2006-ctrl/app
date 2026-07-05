import 'dart:convert';
import 'package:dart_appwrite/dart_appwrite.dart';

/// Cloud Function: calculateBill
/// Recalculates cart totals from cart items.
Future<dynamic> main(final context) async {
  final client = Client()
      .setEndpoint(context.req.variables['APPWRITE_FUNCTION_API_ENDPOINT'] ?? '')
      .setProject(context.req.variables['APPWRITE_FUNCTION_PROJECT_ID'] ?? '')
      .setKey(context.req.variables['APPWRITE_API_KEY'] ?? '');

  final databases = Databases(client);

  try {
    final payload = jsonDecode(context.req.body);
    final cartId = payload['cartId'];

    // Get all cart items
    final cartItems = await databases.listDocuments(
      databaseId: 'smart_qr_db',
      collectionId: 'cart_items',
      queries: [Query.equal('cartId', cartId)],
    );

    double subtotal = 0;
    double totalTax = 0;
    double totalDiscount = 0;

    for (final item in cartItems.documents) {
      final qty = item.data['quantity'] as int;
      final price = (item.data['unitPrice'] as num).toDouble();
      final taxPct = (item.data['taxPercent'] as num?)?.toDouble() ?? 0;
      final discPct = (item.data['discountPercent'] as num?)?.toDouble() ?? 0;

      final lineSubtotal = price * qty;
      final lineDiscount = lineSubtotal * (discPct / 100);
      final lineAfterDiscount = lineSubtotal - lineDiscount;
      final lineTax = lineAfterDiscount * (taxPct / 100);
      final lineTotal = lineAfterDiscount + lineTax;

      subtotal += lineSubtotal;
      totalTax += lineTax;
      totalDiscount += lineDiscount;

      // Update line total in cart item
      await databases.updateDocument(
        databaseId: 'smart_qr_db',
        collectionId: 'cart_items',
        documentId: item.$id,
        data: {'lineTotal': lineTotal},
      );
    }

    final total = subtotal + totalTax - totalDiscount;

    // Update cart totals
    await databases.updateDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'carts',
      documentId: cartId,
      data: {
        'subtotal': subtotal,
        'tax': totalTax,
        'discount': totalDiscount,
        'total': total,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );

    return context.res.json({
      'success': true,
      'subtotal': subtotal,
      'tax': totalTax,
      'discount': totalDiscount,
      'total': total,
    });
  } catch (e) {
    context.error('Error calculating bill: $e');
    return context.res.json({'success': false, 'error': e.toString()}, 500);
  }
}
