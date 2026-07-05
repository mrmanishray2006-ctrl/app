import 'package:flutter/material.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/providers/auth_provider.dart';

// ── Auth Screens ──
import 'package:smart_qr_billing/features/auth/presentation/screens/splash_screen.dart';
import 'package:smart_qr_billing/features/auth/presentation/screens/login_screen.dart';
import 'package:smart_qr_billing/features/auth/presentation/screens/signup_screen.dart';

// ── Owner Screens ──
import 'package:smart_qr_billing/features/owner/dashboard/presentation/screens/owner_dashboard_screen.dart';
import 'package:smart_qr_billing/features/owner/products/presentation/screens/product_list_screen.dart';
import 'package:smart_qr_billing/features/owner/products/presentation/screens/product_form_screen.dart';
import 'package:smart_qr_billing/features/owner/qr_management/presentation/screens/qr_list_screen.dart';
import 'package:smart_qr_billing/features/owner/qr_management/presentation/screens/qr_detail_screen.dart';
import 'package:smart_qr_billing/features/owner/pdf_export/presentation/screens/pdf_export_screen.dart';
import 'package:smart_qr_billing/features/owner/inventory/presentation/screens/inventory_screen.dart';
import 'package:smart_qr_billing/features/owner/sales/presentation/screens/sales_dashboard_screen.dart';
import 'package:smart_qr_billing/features/owner/sales/presentation/screens/order_history_screen.dart';
import 'package:smart_qr_billing/features/owner/subscription/presentation/screens/subscription_screen.dart';
import 'package:smart_qr_billing/features/owner/settings/presentation/screens/store_settings_screen.dart';

// ── Customer Screens ──
import 'package:smart_qr_billing/features/customer/scanner/presentation/screens/scanner_screen.dart';
import 'package:smart_qr_billing/features/customer/cart/presentation/screens/cart_screen.dart';
import 'package:smart_qr_billing/features/customer/checkout/presentation/screens/checkout_screen.dart';
import 'package:smart_qr_billing/features/customer/checkout/presentation/screens/payment_screen.dart';
import 'package:smart_qr_billing/features/customer/checkout/presentation/screens/receipt_screen.dart';
import 'package:smart_qr_billing/features/customer/orders/presentation/screens/order_history_screen.dart'
    as customer;
import 'package:smart_qr_billing/features/customer/home/presentation/screens/customer_home_screen.dart';

/// GoRouter provider with role-based route guards.
final routerProvider = Provider<GoRouter>((ref) {
  final userState = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: (BuildContext context, GoRouterState state) {
      final user = userState.valueOrNull;
      final isOnAuth = state.matchedLocation == '/' ||
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup';

      // Still loading auth state
      if (userState.isLoading) return null;

      // Not logged in → go to login
      if (user == null && !isOnAuth) return '/login';

      // Logged in but on auth page → redirect to dashboard
      if (user != null && isOnAuth) {
        return user.role == UserRole.owner
            ? '/owner/dashboard'
            : '/customer/home';
      }

      // Owner trying to access customer routes
      if (user?.role == UserRole.owner &&
          state.matchedLocation.startsWith('/customer')) {
        return '/owner/dashboard';
      }

      // Customer trying to access owner routes
      if (user?.role == UserRole.customer &&
          state.matchedLocation.startsWith('/owner')) {
        return '/customer/home';
      }

      return null;
    },
    routes: [
      // ── Auth Routes ──
      GoRoute(
        path: '/',
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/signup',
        name: RouteNames.signup,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const SignupScreen(),
        ),
      ),

      // ── Owner Routes ──
      ShellRoute(
        builder: (context, state, child) => OwnerShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/owner/dashboard',
            name: RouteNames.ownerDashboard,
            builder: (context, state) => const OwnerDashboardScreen(),
          ),
          GoRoute(
            path: '/owner/products',
            name: RouteNames.productList,
            builder: (context, state) => const ProductListScreen(),
          ),
          GoRoute(
            path: '/owner/products/new',
            name: RouteNames.productForm,
            builder: (context, state) {
              final productId = state.uri.queryParameters['id'];
              return ProductFormScreen(productId: productId);
            },
          ),
          GoRoute(
            path: '/owner/qr-codes',
            name: RouteNames.qrList,
            builder: (context, state) => const QrListScreen(),
          ),
          GoRoute(
            path: '/owner/qr-codes/:id',
            name: RouteNames.qrDetail,
            builder: (context, state) => QrDetailScreen(
              productId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/owner/pdf-export',
            name: RouteNames.pdfExport,
            builder: (context, state) => const PdfExportScreen(),
          ),
          GoRoute(
            path: '/owner/inventory',
            name: RouteNames.inventory,
            builder: (context, state) => const InventoryScreen(),
          ),
          GoRoute(
            path: '/owner/sales',
            name: RouteNames.salesDashboard,
            builder: (context, state) => const SalesDashboardScreen(),
          ),
          GoRoute(
            path: '/owner/orders',
            name: RouteNames.ownerOrderHistory,
            builder: (context, state) => const OrderHistoryScreen(),
          ),
          GoRoute(
            path: '/owner/subscription',
            name: RouteNames.subscription,
            builder: (context, state) => const SubscriptionScreen(),
          ),
          GoRoute(
            path: '/owner/settings',
            name: RouteNames.storeSettings,
            builder: (context, state) => const StoreSettingsScreen(),
          ),
        ],
      ),

      // ── Customer Routes ──
      ShellRoute(
        builder: (context, state, child) => CustomerShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            name: RouteNames.customerHome,
            builder: (context, state) => const CustomerHomeScreen(),
          ),
          GoRoute(
            path: '/customer/scanner',
            name: RouteNames.scanner,
            pageBuilder: (context, state) => _buildTransitionPage(
              state: state,
              child: const ScannerScreen(),
              slideUp: true,
            ),
          ),
          GoRoute(
            path: '/customer/cart',
            name: RouteNames.cart,
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/customer/checkout',
            name: RouteNames.checkout,
            builder: (context, state) => const CheckoutScreen(),
          ),
          GoRoute(
            path: '/customer/payment/:orderId',
            name: RouteNames.payment,
            pageBuilder: (context, state) => _buildTransitionPage(
              state: state,
              child: PaymentScreen(
                orderId: state.pathParameters['orderId']!,
              ),
            ),
          ),
          GoRoute(
            path: '/customer/receipt/:orderId',
            name: RouteNames.receipt,
            pageBuilder: (context, state) => _buildTransitionPage(
              state: state,
              child: ReceiptScreen(
                orderId: state.pathParameters['orderId']!,
              ),
            ),
          ),
          GoRoute(
            path: '/customer/orders',
            name: RouteNames.customerOrderHistory,
            builder: (context, state) =>
                const customer.CustomerOrderHistoryScreen(),
          ),
        ],
      ),
    ],
  );
});

/// Owner shell with bottom navigation bar.
class OwnerShellScreen extends StatelessWidget {
  final Widget child;
  const OwnerShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_2_outlined),
            selectedIcon: Icon(Icons.qr_code_2),
            label: 'QR Codes',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Sales',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/owner/dashboard')) return 0;
    if (location.startsWith('/owner/products') ||
        location.startsWith('/owner/inventory')) return 1;
    if (location.startsWith('/owner/qr') ||
        location.startsWith('/owner/pdf')) return 2;
    if (location.startsWith('/owner/sales') ||
        location.startsWith('/owner/orders')) return 3;
    if (location.startsWith('/owner/settings') ||
        location.startsWith('/owner/subscription')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.goNamed(RouteNames.ownerDashboard);
        break;
      case 1:
        context.goNamed(RouteNames.productList);
        break;
      case 2:
        context.goNamed(RouteNames.qrList);
        break;
      case 3:
        context.goNamed(RouteNames.salesDashboard);
        break;
      case 4:
        context.goNamed(RouteNames.storeSettings);
        break;
    }
  }
}

/// Customer shell with bottom navigation bar.
class CustomerShellScreen extends StatelessWidget {
  final Widget child;
  const CustomerShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/customer/home')) return 0;
    if (location.startsWith('/customer/scanner')) return 1;
    if (location.startsWith('/customer/cart') ||
        location.startsWith('/customer/checkout') ||
        location.startsWith('/customer/payment')) return 2;
    if (location.startsWith('/customer/orders') ||
        location.startsWith('/customer/receipt')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.goNamed(RouteNames.customerHome);
        break;
      case 1:
        context.goNamed(RouteNames.scanner);
        break;
      case 2:
        context.goNamed(RouteNames.cart);
        break;
      case 3:
        context.goNamed(RouteNames.customerOrderHistory);
        break;
    }
  }
}
