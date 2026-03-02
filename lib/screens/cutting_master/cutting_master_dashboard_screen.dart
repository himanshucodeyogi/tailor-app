import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';

final _cuttingMasterDashProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return await api.cuttingMasterGet(ApiEndpoints.cuttingMasterDashboard)
      as Map<String, dynamic>;
});

class CuttingMasterDashboardScreen extends ConsumerStatefulWidget {
  const CuttingMasterDashboardScreen({super.key});

  @override
  ConsumerState<CuttingMasterDashboardScreen> createState() =>
      _CuttingMasterDashboardScreenState();
}

class _CuttingMasterDashboardScreenState
    extends ConsumerState<CuttingMasterDashboardScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(_cuttingMasterDashProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cutting Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment_ind),
            tooltip: 'Bulk Assign Tailor',
            onPressed: () => context.push('/cuttingmaster/orders/bulk-assign'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(_cuttingMasterDashProvider),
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
            onRefresh: () async =>
                ref.invalidate(_cuttingMasterDashProvider),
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
                            label: 'Cutting Pending',
                            value: '${stats['cuttingPending']}',
                            color: AppColors.warningAmber)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _StatCard(
                            label: 'Cutting Done',
                            value: '${stats['cuttingDone']}',
                            color: AppColors.successGreen)),
                  ],
                ),
                const SizedBox(height: 20),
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
                const Text('Orders',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (filteredOrders.isEmpty)
                  Center(
                      child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(_searchQuery.isNotEmpty
                        ? 'No orders matching "$_searchQuery"'
                        : 'No orders assigned'),
                  )),
                ...filteredOrders.map((o) {
                  final order = o as Map<String, dynamic>;
                  final customer =
                      order['customer'] as Map<String, dynamic>?;
                  final cuttingStatus =
                      order['cuttingStatus'] as String? ?? 'Pending';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(order['orderNumber'] as String,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (customer != null)
                            Text(customer['name'] as String),
                          Text(order['garmentType'] as String,
                              style:
                                  const TextStyle(color: Colors.grey)),
                          if (order['assignedTailor'] != null)
                            Text(
                              'Tailor: ${(order['assignedTailor'] as Map<String, dynamic>)['name']}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.blue),
                            ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: cuttingStatus == 'Done'
                              ? AppColors.successGreen
                              : AppColors.warningAmber,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Cutting $cuttingStatus',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                      ),
                      onTap: () => context.push(
                          '/cuttingmaster/orders/${order['id']}'),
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
