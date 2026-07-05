/// App-wide configuration constants for Appwrite and environment settings.
class AppConfig {
  AppConfig._();

  // ── Appwrite ──
  static const String appwriteEndpoint = 'https://cloud.appwrite.io/v1';
  static const String appwriteProjectId = 'YOUR_PROJECT_ID'; // TODO: Replace
  static const String appwriteDatabaseId = 'smart_qr_db';

  // ── Collection IDs ──
  static const String usersCollectionId = 'users';
  static const String storesCollectionId = 'stores';
  static const String productsCollectionId = 'products';
  static const String qrCodesCollectionId = 'qr_codes';
  static const String cartsCollectionId = 'carts';
  static const String cartItemsCollectionId = 'cart_items';
  static const String ordersCollectionId = 'orders';
  static const String orderItemsCollectionId = 'order_items';
  static const String paymentsCollectionId = 'payments';
  static const String subscriptionsCollectionId = 'subscriptions';

  // ── Storage Bucket IDs ──
  static const String productImagesBucketId = 'product-images';
  static const String qrImagesBucketId = 'qr-images';
  static const String qrPdfsBucketId = 'qr-pdfs';
  static const String receiptsBucketId = 'receipts';

  // ── Appwrite Function IDs ──
  static const String createProductQrFnId = 'create-product-qr';
  static const String exportQrPdfFnId = 'export-qr-pdf';
  static const String calculateBillFnId = 'calculate-bill';
  static const String createOrderFnId = 'create-order';
  static const String verifyPaymentFnId = 'verify-payment';
  static const String deductStockFnId = 'deduct-stock';
  static const String checkSubscriptionFnId = 'check-subscription';

  // ── Razorpay ──
  static const String razorpayKeyId = 'YOUR_RAZORPAY_KEY'; // TODO: Replace
  static const String razorpayKeySecret = ''; // Server-side only

  // ── App Settings ──
  static const String appName = 'Smart QR Billing';
  static const int lowStockThreshold = 10;
  static const int qrVersion = 1;
}
