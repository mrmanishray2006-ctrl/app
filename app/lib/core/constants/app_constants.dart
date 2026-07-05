/// Route name constants used across the app.
class RouteNames {
  RouteNames._();

  // ── Auth ──
  static const String splash = 'splash';
  static const String login = 'login';
  static const String signup = 'signup';

  // ── Owner ──
  static const String ownerDashboard = 'ownerDashboard';
  static const String productList = 'productList';
  static const String productForm = 'productForm';
  static const String qrList = 'qrList';
  static const String qrDetail = 'qrDetail';
  static const String pdfExport = 'pdfExport';
  static const String inventory = 'inventory';
  static const String salesDashboard = 'salesDashboard';
  static const String ownerOrderHistory = 'ownerOrderHistory';
  static const String subscription = 'subscription';
  static const String storeSettings = 'storeSettings';

  // ── Customer ──
  static const String customerHome = 'customerHome';
  static const String scanner = 'scanner';
  static const String cart = 'cart';
  static const String checkout = 'checkout';
  static const String payment = 'payment';
  static const String receipt = 'receipt';
  static const String customerOrderHistory = 'customerOrderHistory';
}

/// Role enum for user types.
enum UserRole {
  owner,
  customer;

  String get label {
    switch (this) {
      case UserRole.owner:
        return 'Owner';
      case UserRole.customer:
        return 'Customer';
    }
  }

  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'owner':
        return UserRole.owner;
      case 'customer':
        return UserRole.customer;
      default:
        throw ArgumentError('Unknown role: $value');
    }
  }
}
