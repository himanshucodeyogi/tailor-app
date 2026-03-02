import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/error_handler.dart';
import '../../widgets/order/order_status_badge.dart';

final _dashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return await api.adminGet(ApiEndpoints.dashboard) as Map<String, dynamic>;
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(_dashboardProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(_dashboardProvider),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/');
            },
          ),
        ],
      ),
      drawer: _AdminDrawer(),
      body: dashAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, st) {
          // Auto-handle 401 errors and display error UI
          return const SizedBox().handleError(
            context,
            ref,
            e,
            st,
            onRetry: () => ref.invalidate(_dashboardProvider),
          );
        },
        data: (data) {
          final stats = data['stats'] as Map<String, dynamic>;
          final recentOrders = data['recentOrders'] as List;
          final lowStockItems = data['lowStockItems'] as List;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_dashboardProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Welcome, ${auth.name}!',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                // Stats Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _StatCard(
                      label: 'Customers',
                      value: '${stats['totalCustomers']}',
                      icon: Icons.people,
                      color: AppColors.primary,
                      onTap: () => context.push('/admin/customers'),
                    ),
                    _StatCard(
                      label: 'Active Orders',
                      value: '${stats['totalActiveOrders']}',
                      icon: Icons.receipt_long,
                      color: AppColors.accent,
                      onTap: () => context.push('/admin/orders'),
                    ),
                    _StatCard(
                      label: 'Ready for Pickup',
                      value: '${stats['readyForPickup']}',
                      icon: Icons.check_circle,
                      color: AppColors.successGreen,
                    ),
                    _StatCard(
                      label: 'Pending Approvals',
                      value: '${stats['pendingApprovals'] ?? 0}',
                      icon: Icons.hourglass_top,
                      color: Colors.orange,
                      onTap: () => context.push('/admin/orders/pending-approvals'),
                    ),
                    _StatCard(
                      label: 'Low Stock',
                      value: '${stats['lowStockCount']}',
                      icon: Icons.warning,
                      color: stats['lowStockCount'] > 0
                          ? AppColors.lowStockRed
                          : Colors.grey,
                      onTap: () => context.push('/admin/inventory'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (lowStockItems.isNotEmpty) ...[
                  const Text('Low Stock Alerts',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...lowStockItems.map((item) => Card(
                        color: Colors.red.shade50,
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          leading: const Icon(Icons.warning,
                              color: AppColors.lowStockRed),
                          title: Text(item['itemName'] as String),
                          subtitle: Text(
                              '${item['quantity']} ${item['unit']} remaining'),
                          trailing: Text(
                              'Min: ${item['lowStockThreshold']}',
                              style: const TextStyle(color: Colors.red)),
                        ),
                      )),
                  const SizedBox(height: 20),
                ],
                const Text('Recent Orders',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...recentOrders.map((o) {
                  final order = o as Map<String, dynamic>;
                  final customer =
                      order['customer'] as Map<String, dynamic>?;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: ListTile(
                      title: Text(order['orderNumber'] as String),
                      subtitle: Text(customer != null
                          ? '${customer['name']} - ${order['garmentType']}'
                          : order['garmentType'] as String),
                      trailing: OrderStatusBadge(
                          status: order['status'] as String),
                      onTap: () =>
                          context.push('/admin/orders/${order['id']}'),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 6),
              Text(value,
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color)),
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminDrawer extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.content_cut, color: Colors.white, size: 36),
                SizedBox(height: 8),
                Text('Tailor Flow',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context);
              context.go('/admin/dashboard');
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Customers'),
            onTap: () {
              Navigator.pop(context);
              context.push('/admin/customers');
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Orders'),
            onTap: () {
              Navigator.pop(context);
              context.push('/admin/orders');
            },
          ),
          ListTile(
            leading: const Icon(Icons.hourglass_top, color: Colors.orange),
            title: const Text('Pending Approvals'),
            onTap: () {
              Navigator.pop(context);
              context.push('/admin/orders/pending-approvals');
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text('Inventory'),
            onTap: () {
              Navigator.pop(context);
              context.push('/admin/inventory');
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_pin),
            title: const Text('Tailors'),
            onTap: () {
              Navigator.pop(context);
              context.push('/admin/tailors');
            },
          ),
          ListTile(
            leading: const Icon(Icons.content_cut, color: AppColors.warningAmber),
            title: const Text('Cutting Masters'),
            onTap: () {
              Navigator.pop(context);
              context.push('/admin/cutting-masters');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () async {
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/');
            },
          ),
        ],
      ),
    );
  }
}
