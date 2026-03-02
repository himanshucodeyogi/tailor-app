import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_colors.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/public/track_order_screen.dart';
import 'screens/shop/shop_selection_screen.dart';
import 'screens/auth/admin_login_screen.dart';
import 'screens/auth/tailor_login_screen.dart';
import 'screens/admin/dashboard_screen.dart';
import 'screens/admin/customers/customer_list_screen.dart';
import 'screens/admin/customers/customer_detail_screen.dart';
import 'screens/admin/customers/customer_form_screen.dart';
import 'screens/admin/orders/order_list_screen.dart';
import 'screens/admin/orders/order_detail_screen.dart';
import 'screens/admin/orders/order_form_screen.dart';
import 'screens/admin/orders/bulk_assign_screen.dart';
import 'screens/admin/orders/pending_approvals_screen.dart';
import 'screens/admin/inventory/inventory_screen.dart';
import 'screens/admin/tailors/tailor_list_screen.dart';
import 'screens/admin/tailors/tailor_form_screen.dart';
import 'screens/admin/cutting_masters/cutting_master_list_screen.dart';
import 'screens/admin/cutting_masters/cutting_master_form_screen.dart';
import 'screens/tailor/tailor_dashboard_screen.dart';
import 'screens/tailor/tailor_order_detail_screen.dart';
import 'screens/auth/cutting_master_login_screen.dart';
import 'screens/cutting_master/cutting_master_dashboard_screen.dart';
import 'screens/cutting_master/cutting_master_order_detail_screen.dart';
import 'screens/cutting_master/cutting_master_bulk_assign_screen.dart';
// edit_measurements_screen removed from tailor routes (view-only now)

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppColors.primary,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
    ],
    child: const TailorApp(),
  ));
}

class TailorApp extends ConsumerStatefulWidget {
  const TailorApp({super.key});

  @override
  ConsumerState<TailorApp> createState() => _TailorAppState();
}

class _TailorAppState extends ConsumerState<TailorApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = _buildRouter(ref);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    // Refresh router redirects when auth state changes
    ref.listen(authProvider, (_, __) => _router.refresh());

    if (auth.isInitializing) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: AppColors.primary,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.content_cut, size: 64, color: Colors.white),
                SizedBox(height: 16),
                Text(
                  'Tailor Flow',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 24),
                CircularProgressIndicator(color: Colors.white),
              ],
            ),
          ),
        ),
      );
    }

    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'Tailor Flow',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          color: const Color(0xFF1E1E1E),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Color(0xFF1E1E1E),
        ),
      ),
      routerConfig: _router,
    );
  }

  GoRouter _buildRouter(WidgetRef ref) {
    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final auth = ref.read(authProvider);
        final loc = state.matchedLocation;

        // Protect admin routes — need shop + admin role
        if (loc.startsWith('/admin') && loc != '/admin/login') {
          if (auth.role != UserRole.admin) {
            if (!auth.hasShop) return '/shop/admin';
            return '/admin/login';
          }
        }

        // Protect tailor routes — need shop + tailor role
        if (loc.startsWith('/tailor') && loc != '/tailor/login') {
          if (auth.role != UserRole.tailor) {
            if (!auth.hasShop) return '/shop/tailor';
            return '/tailor/login';
          }
        }

        // Protect cutting master routes — need shop + cuttingMaster role
        if (loc.startsWith('/cuttingmaster') && loc != '/cuttingmaster/login') {
          if (auth.role != UserRole.cuttingMaster) {
            if (!auth.hasShop) return '/shop/cuttingmaster';
            return '/cuttingmaster/login';
          }
        }

        // Admin login requires shop selection first
        if (loc == '/admin/login' && !auth.hasShop) {
          return '/shop/admin';
        }

        // Tailor login requires shop selection first
        if (loc == '/tailor/login' && !auth.hasShop) {
          return '/shop/tailor';
        }

        // Cutting master login requires shop selection first
        if (loc == '/cuttingmaster/login' && !auth.hasShop) {
          return '/shop/cuttingmaster';
        }

        // Redirect logged-in users away from login pages
        if (loc == '/admin/login' && auth.role == UserRole.admin) {
          return '/admin/dashboard';
        }
        if (loc == '/tailor/login' && auth.role == UserRole.tailor) {
          return '/tailor/dashboard';
        }
        if (loc == '/cuttingmaster/login' && auth.role == UserRole.cuttingMaster) {
          return '/cuttingmaster/dashboard';
        }

        return null;
      },
      routes: [
        GoRoute(
            path: '/',
            builder: (_, __) => const HomeScreen()),
        GoRoute(
            path: '/track',
            builder: (_, __) => const TrackOrderScreen()),

        // Shop selection
        GoRoute(
            path: '/shop/:role',
            builder: (_, s) => ShopSelectionScreen(
                targetRole: s.pathParameters['role'] ?? 'admin')),

        // Admin auth
        GoRoute(
            path: '/admin/login',
            builder: (_, __) => const AdminLoginScreen()),

        // Admin routes
        GoRoute(
            path: '/admin/dashboard',
            builder: (_, __) => const DashboardScreen()),
        GoRoute(
            path: '/admin/customers',
            builder: (_, __) => const CustomerListScreen()),
        GoRoute(
            path: '/admin/customers/new',
            builder: (_, __) => const CustomerFormScreen()),
        GoRoute(
            path: '/admin/customers/:id',
            builder: (_, s) =>
                CustomerDetailScreen(customerId: s.pathParameters['id']!)),
        GoRoute(
            path: '/admin/customers/:id/edit',
            builder: (_, s) =>
                CustomerFormScreen(customerId: s.pathParameters['id'])),
        GoRoute(
            path: '/admin/orders',
            builder: (_, __) => const OrderListScreen()),
        GoRoute(
            path: '/admin/orders/bulk-assign',
            builder: (_, __) => const BulkAssignScreen()),
        GoRoute(
            path: '/admin/orders/pending-approvals',
            builder: (_, __) => const PendingApprovalsScreen()),
        GoRoute(
            path: '/admin/orders/new',
            builder: (_, s) => OrderFormScreen(
                preselectedCustomerId:
                    s.uri.queryParameters['customerId'])),
        GoRoute(
            path: '/admin/orders/:id',
            builder: (_, s) =>
                OrderDetailScreen(orderId: s.pathParameters['id']!)),
        GoRoute(
            path: '/admin/orders/:id/edit',
            builder: (_, s) =>
                OrderFormScreen(orderId: s.pathParameters['id'])),
        GoRoute(
            path: '/admin/inventory',
            builder: (_, __) => const InventoryScreen()),
        GoRoute(
            path: '/admin/tailors',
            builder: (_, __) => const TailorListScreen()),
        GoRoute(
            path: '/admin/tailors/new',
            builder: (_, __) => const TailorFormScreen()),
        GoRoute(
            path: '/admin/cutting-masters',
            builder: (_, __) => const CuttingMasterListScreen()),
        GoRoute(
            path: '/admin/cutting-masters/new',
            builder: (_, __) => const CuttingMasterFormScreen()),

        // Tailor auth
        GoRoute(
            path: '/tailor/login',
            builder: (_, __) => const TailorLoginScreen()),

        // Tailor routes
        GoRoute(
            path: '/tailor/dashboard',
            builder: (_, __) => const TailorDashboardScreen()),
        GoRoute(
            path: '/tailor/orders/:id',
            builder: (_, s) =>
                TailorOrderDetailScreen(orderId: s.pathParameters['id']!)),
        // Measurements are now view-only for tailors (shown in order detail)

        // Cutting Master auth
        GoRoute(
            path: '/cuttingmaster/login',
            builder: (_, __) => const CuttingMasterLoginScreen()),

        // Cutting Master routes
        GoRoute(
            path: '/cuttingmaster/dashboard',
            builder: (_, __) => const CuttingMasterDashboardScreen()),
        GoRoute(
            path: '/cuttingmaster/orders/bulk-assign',
            builder: (_, __) => const CuttingMasterBulkAssignScreen()),
        GoRoute(
            path: '/cuttingmaster/orders/:id',
            builder: (_, s) => CuttingMasterOrderDetailScreen(
                orderId: s.pathParameters['id']!)),
      ],
    );
  }
}
