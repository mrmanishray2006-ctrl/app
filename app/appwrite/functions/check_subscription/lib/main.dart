import 'dart:convert';
import 'package:dart_appwrite/dart_appwrite.dart';

/// Cloud Function: checkSubscription
/// Scheduled CRON: Runs daily to expire subscriptions past endDate.
Future<dynamic> main(final context) async {
  final client = Client()
      .setEndpoint(context.req.variables['APPWRITE_FUNCTION_API_ENDPOINT'] ?? '')
      .setProject(context.req.variables['APPWRITE_FUNCTION_PROJECT_ID'] ?? '')
      .setKey(context.req.variables['APPWRITE_API_KEY'] ?? '');

  final databases = Databases(client);

  try {
    final now = DateTime.now().toIso8601String();

    // Find active subscriptions that have expired
    final expiredSubs = await databases.listDocuments(
      databaseId: 'smart_qr_db',
      collectionId: 'subscriptions',
      queries: [
        Query.equal('status', 'active'),
        Query.lessThan('endDate', now),
      ],
    );

    int expiredCount = 0;

    for (final sub in expiredSubs.documents) {
      // Expire subscription
      await databases.updateDocument(
        databaseId: 'smart_qr_db',
        collectionId: 'subscriptions',
        documentId: sub.$id,
        data: {'status': 'expired'},
      );

      // Update store subscription status
      final stores = await databases.listDocuments(
        databaseId: 'smart_qr_db',
        collectionId: 'stores',
        queries: [Query.equal('ownerId', sub.data['ownerId'])],
      );

      for (final store in stores.documents) {
        await databases.updateDocument(
          databaseId: 'smart_qr_db',
          collectionId: 'stores',
          documentId: store.$id,
          data: {'subscriptionStatus': 'expired'},
        );
      }

      expiredCount++;
    }

    return context.res.json({
      'success': true,
      'expiredCount': expiredCount,
      'checkedAt': now,
    });
  } catch (e) {
    context.error('Error checking subscriptions: $e');
    return context.res.json({'success': false, 'error': e.toString()}, 500);
  }
}
