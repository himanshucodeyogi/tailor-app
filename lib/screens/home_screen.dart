import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/api_endpoints.dart';
import '../core/constants/app_colors.dart';
import '../core/errors/api_exception.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/order/order_status_stepper.dart';
import '../widgets/order/order_status_badge.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _ShopData {
  final String name;
  final String code;
  final String address;
  final String phone;

  _ShopData({
    required this.name,
    required this.code,
    required this.address,
    required this.phone,
  });
}

class _OrderWithShop {
  final Order order;
  final _ShopData? shop;

  _OrderWithShop({required this.order, this.shop});
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _phoneCtrl = TextEditingController();
  final _shopCodeCtrl = TextEditingController();
  bool _isLoading = false;
  String? _error;
  String? _customerName;
  List<_OrderWithShop> _ordersWithShop = [];
  bool _hasSavedSession = false;

  @override
  void initState() {
    super.initState();
    _loadSavedSession();
  }

  Future<void> _loadSavedSession() async {
    final api = ref.read(apiServiceProvider);
    final saved = await api.getUserPhone();
    final phone = saved['phone'];
    if (phone != null && phone.isNotEmpty) {
      _phoneCtrl.text = phone;
      _shopCodeCtrl.text = saved['shopCode'] ?? '';
      setState(() => _hasSavedSession = true);
      _track();
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _shopCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _track() async {
    if (_phoneCtrl.text.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _ordersWithShop = [];
      _customerName = null;
    });
    try {
      final api = ref.read(apiServiceProvider);
      final body = <String, dynamic>{
        'phone': _phoneCtrl.text.trim(),
      };
      if (_shopCodeCtrl.text.trim().isNotEmpty) {
        body['shopCode'] = _shopCodeCtrl.text.trim();
      }
      final data = await api.publicPost(ApiEndpoints.trackOrder, body);
      final customer = data['customer'] as Map<String, dynamic>;
      // Top-level shop (used as fallback)
      final shopRaw = data['shop'];
      final topShop = shopRaw is Map<String, dynamic> ? shopRaw : null;

      final ordersData = data['orders'] as List;
      final ordersWithShop = <_OrderWithShop>[];

      for (var orderData in ordersData) {
        final orderMap = orderData as Map<String, dynamic>;
        final order = Order.fromJson(orderMap);

        // Try per-order shop data first, fallback to top-level shop
        final orderShopMap = orderMap['shop'];
        final shopMap = (orderShopMap is Map<String, dynamic>) ? orderShopMap : topShop;

        _ShopData? shopData;
        if (shopMap != null) {
          shopData = _ShopData(
            name: shopMap['name']?.toString() ?? '',
            code: shopMap['code']?.toString() ?? '',
            address: shopMap['address']?.toString() ?? '',
            phone: shopMap['phone']?.toString() ?? '',
          );
        }

        ordersWithShop.add(_OrderWithShop(order: order, shop: shopData));
      }

      // Save session after successful search
      await api.saveUserPhone(
        _phoneCtrl.text.trim(),
        _shopCodeCtrl.text.trim(),
      );

      // Sort: Ready for Pickup orders first
      ordersWithShop.sort((a, b) {
        if (a.order.status == 'Ready for Pickup' && b.order.status != 'Ready for Pickup') {
          return -1;
        }
        if (b.order.status == 'Ready for Pickup' && a.order.status != 'Ready for Pickup') {
          return 1;
        }
        return 0;
      });

      setState(() {
        _customerName = customer['name'] as String;
        _ordersWithShop = ordersWithShop;
        _isLoading = false;
        _hasSavedSession = true;
      });

      // Show notification for Ready for Pickup orders
      _showPickupNotifications();
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  void _showPickupNotifications() {
    final readyOrders =
        _ordersWithShop.where((o) => o.order.status == 'Ready for Pickup').toList();
    if (readyOrders.isEmpty || !mounted) return;

    final message = readyOrders.length == 1
        ? 'Order ${readyOrders.first.order.orderNumber} is Ready for Pickup!'
        : '${readyOrders.length} orders are Ready for Pickup!';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.successGreen,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _clearSavedSession() async {
    final api = ref.read(apiServiceProvider);
    await api.clearUserPhone();
    setState(() {
      _hasSavedSession = false;
      _phoneCtrl.clear();
      _shopCodeCtrl.clear();
      _customerName = null;
      _ordersWithShop = [];
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final readyOrders =
        _ordersWithShop.where((o) => o.order.status == 'Ready for Pickup').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tailor Flow'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: AppColors.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.content_cut, size: 48, color: Colors.white),
                  SizedBox(height: 8),
                  Text(
                    'Tailor Flow',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Management App',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.search, color: AppColors.primary),
              title: const Text('Order Search'),
              selected: true,
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings,
                  color: AppColors.primary),
              title: const Text('Shop Owner'),
              subtitle: const Text('Dashboard, Orders, Customers, Inventory'),
              onTap: () {
                Navigator.pop(context);
                final auth = ref.read(authProvider);
                if (auth.role == UserRole.admin) {
                  context.push('/admin/dashboard');
                } else if (auth.hasShop) {
                  context.push('/admin/login');
                } else {
                  context.push('/shop/admin');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.person, color: AppColors.accent),
              title: const Text('Tailor'),
              subtitle: const Text('Tailor Dashboard & Orders'),
              onTap: () {
                Navigator.pop(context);
                final auth = ref.read(authProvider);
                if (auth.role == UserRole.tailor) {
                  context.push('/tailor/dashboard');
                } else if (auth.hasShop) {
                  context.push('/tailor/login');
                } else {
                  context.push('/shop/tailor');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_cut,
                  color: AppColors.warningAmber),
              title: const Text('Cutting Master'),
              subtitle: const Text('Cutting Dashboard & Orders'),
              onTap: () {
                Navigator.pop(context);
                final auth = ref.read(authProvider);
                if (auth.role == UserRole.cuttingMaster) {
                  context.push('/cuttingmaster/dashboard');
                } else if (auth.hasShop) {
                  context.push('/cuttingmaster/login');
                } else {
                  context.push('/shop/cuttingmaster');
                }
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Shop Owner Pages',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard'),
              dense: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/dashboard');
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Orders'),
              dense: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/orders');
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_outlined),
              title: const Text('Customers'),
              dense: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/customers');
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Inventory'),
              dense: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/inventory');
              },
            ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: const Text('Tailors'),
              dense: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/tailors');
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_cut_outlined),
              title: const Text('Cutting Masters'),
              dense: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/admin/cutting-masters');
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Tailor Pages',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_customize_outlined),
              title: const Text('Tailor Dashboard'),
              dense: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/tailor/dashboard');
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Cutting Master Pages',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.content_cut_outlined),
              title: const Text('Cutting Dashboard'),
              dense: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/cuttingmaster/dashboard');
              },
            ),
            const Divider(),
            Consumer(
              builder: (context, ref, _) {
                final isDark = ref.watch(themeProvider) == ThemeMode.dark;
                return SwitchListTile(
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                  title: const Text('Dark Mode'),
                  value: isDark,
                  onChanged: (_) =>
                      ref.read(themeProvider.notifier).toggle(),
                );
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.content_cut, size: 60, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              'Track Your Order',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Enter your mobile number to check order status',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _shopCodeCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Shop Code (optional)',
                        prefixIcon: Icon(Icons.store),
                        border: OutlineInputBorder(),
                        hintText: 'e.g. KHAN1234',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                        hintText: '10-digit mobile number',
                      ),
                      onSubmitted: (_) => _track(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _track,
                            icon: const Icon(Icons.search),
                            label: const Text('Search Order'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              textStyle: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                        if (_hasSavedSession) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: _clearSavedSession,
                            icon: const Icon(Icons.clear),
                            tooltip: 'Clear saved session',
                            style: IconButton.styleFrom(
                              foregroundColor: Colors.grey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(_error!,
                              style: const TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (_customerName != null) ...[
              const SizedBox(height: 16),
              // Ready for Pickup banner
              if (readyOrders.isNotEmpty)
                Card(
                  color: AppColors.successGreen,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ready for Pickup!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                readyOrders
                                    .map((o) => o.order.orderNumber)
                                    .join(', '),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (readyOrders.isNotEmpty) const SizedBox(height: 8),
              Text(
                'Orders for $_customerName',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._ordersWithShop.map((ows) => _OrderCard(order: ows.order, shop: ows.shop)),
              if (_ordersWithShop.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No orders found',
                          style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final _ShopData? shop;

  const _OrderCard({required this.order, this.shop});

  @override
  Widget build(BuildContext context) {
    final isReady = order.status == 'Ready for Pickup';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: isReady
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.successGreen, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop info
            if (shop != null && shop!.name.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.primary.withOpacity(0.15)
                      : AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(isDark ? 0.4 : 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.store, color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            shop!.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: isDark ? Colors.white : AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (shop!.address.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              size: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              shop!.address,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.grey[400] : Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (shop!.phone.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.phone,
                              size: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            shop!.phone,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                OrderStatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text('Garment: ${order.garmentType}',
                style: const TextStyle(color: Colors.grey)),
            if (order.dueDate != null)
              Text(
                'Due: ${order.dueDate!.day}/${order.dueDate!.month}/${order.dueDate!.year}',
                style: const TextStyle(color: Colors.grey),
              ),
            if (order.status == 'Ready for Pickup' && order.readyPhotoUrl != null) ...[
              const Divider(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  order.readyPhotoUrl!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stack) =>
                      const SizedBox(
                    height: 200,
                    child: Center(child: Icon(Icons.broken_image, size: 48, color: Colors.grey)),
                  ),
                ),
              ),
            ],
            const Divider(height: 24),
            OrderStatusStepper(
              currentStatus: order.status,
              currentIndex: order.statusIndex,
            ),
          ],
        ),
      ),
    );
  }
}
