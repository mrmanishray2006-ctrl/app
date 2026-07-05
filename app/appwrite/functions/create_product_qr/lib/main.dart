import 'dart:convert';
import 'package:dart_appwrite/dart_appwrite.dart';

/// Cloud Function: createProductQr
/// Trigger: After product creation
/// Generates a QR code image and creates a qr_codes document.
Future<dynamic> main(final context) async {
  final client = Client()
      .setEndpoint(context.req.variables['APPWRITE_FUNCTION_API_ENDPOINT'] ?? '')
      .setProject(context.req.variables['APPWRITE_FUNCTION_PROJECT_ID'] ?? '')
      .setKey(context.req.variables['APPWRITE_API_KEY'] ?? '');

  final databases = Databases(client);
  final storage = Storage(client);

  try {
    final payload = jsonDecode(context.req.body);
    final productId = payload['productId'];
    final storeId = payload['storeId'];
    final sku = payload['sku'];
    final productName = payload['name'];

    // Generate QR value
    final qrData = jsonEncode({
      'v': 1,
      'sid': storeId,
      'pid': productId,
      'sku': sku,
    });
    final qrValue = base64Url.encode(utf8.encode(qrData));

    // Create QR codes document
    final qrDoc = await databases.createDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'qr_codes',
      documentId: ID.unique(),
      data: {
        'productId': productId,
        'storeId': storeId,
        'qrValue': qrValue,
        'qrImageUrl': '', // Will be updated when QR image is generated client-side
        'pdfUrl': '',
        'createdAt': DateTime.now().toIso8601String(),
      },
      permissions: [
        Permission.read(Role.any()),
      ],
    );

    // Update product with QR code value
    await databases.updateDocument(
      databaseId: 'smart_qr_db',
      collectionId: 'products',
      documentId: productId,
      data: {
        'qrCodeValue': qrValue,
      },
    );

    return context.res.json({
      'success': true,
      'qrCodeId': qrDoc.$id,
      'qrValue': qrValue,
    });
  } catch (e) {
    context.error('Error creating QR: $e');
    return context.res.json({
      'success': false,
      'error': e.toString(),
    }, 500);
  }
}
