import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/order/order_status_badge.dart';

final _tailorDashProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return await api.tailorGet(ApiEndpoints.tailorDashboard)
      as Map<String, dynamic>;
});

class TailorDashboardScreen extends ConsumerStatefulWidget {
  const TailorDashboardScreen({super.key});

  @override
  ConsumerState<TailorDashboardScreen> createState() =>
      _TailorDashboardScreenState();
}

class _TailorDashboardScreenState
    extends ConsumerState<TailorDashboardScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(_tailorDashProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(_tailorDashProvider),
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
      body: dashAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) {
          final stats = data['stats'] as Map<String, dynamic>;
          final allOrders = data['orders'] as List;

          final filteredOrders = _searchQuery.isEmpty
              ? allOrders
              : allOrders.where((o) {
                  final orderNum =
                      (o as Map<String, dynamic>)['orderNumber'] as String? ??
                          '';
                  return orderNum
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase());
                }).toList();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_tailorDashProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Welcome, ${auth.name}!',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                        child: _StatCard(
                            label: 'Total Orders',
                            value: '${stats['totalOrders']}',
                            color: AppColors.primary)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _StatCard(
                            label: 'In Progress',
                            value: '${stats['inProgress']}',
                            color: AppColors.warningAmber)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _StatCard(
                            label: 'Ready',
                            value: '${stats['readyForPickup']}',
                            color: AppColors.successGreen)),
                  ],
                ),
                const SizedBox(height: 20),
                // Search bar
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search by Order ID (e.g. 5A)',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 0),
                    isDense: true,
                  ),
                  onChanged: (v) =>
                      setState(() => _searchQuery = v.trim()),
                ),
                const SizedBox(height: 12),
                const Text('Active Orders',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (filteredOrders.isEmpty)
                  Center(
                      child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(_searchQuery.isNotEmpty
                        ? 'No orders matching "$_searchQuery"'
                        : 'No active orders'),
                  )),
                ...filteredOrders.map((o) {
                  final order = o as Map<String, dynamic>;
                  final customer =
                      order['customer'] as Map<String, dynamic>?;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(order['orderNumber'] as String,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (customer != null) Text(customer['name'] as String),
                          Text(order['garmentType'] as String,
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      trailing: OrderStatusBadge(
                          status: order['status'] as String),
                      onTap: () => context
                          .push('/tailor/orders/${order['id']}'),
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
  final Color color;

  const _StatCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(height: 4),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
