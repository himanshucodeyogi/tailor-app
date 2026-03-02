import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/order_provider.dart';
import '../../../models/order.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/order/order_status_badge.dart';

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderProvider.notifier).loadOrders();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderProvider);

    final filteredOrders = _searchQuery.isEmpty
        ? state.orders
        : state.orders
            .where((o) => o.orderNumber
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment_ind),
            tooltip: 'Bulk Assign',
            onPressed: () => context.push('/admin/orders/bulk-assign'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/orders/new'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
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
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
            ),
          ),
          // Status filter tabs
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                _StatusChip(
                  label: 'All',
                  status: 'all',
                  selected: state.selectedStatus == 'all',
                  onTap: () => ref
                      .read(orderProvider.notifier)
                      .loadOrders(status: 'all'),
                ),
                ...Order.statuses.map((s) => _StatusChip(
                      label: s,
                      status: s,
                      selected: state.selectedStatus == s,
                      onTap: () => ref
                          .read(orderProvider.notifier)
                          .loadOrders(status: s),
                    )),
              ],
            ),
          ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(child: Text(state.error!))
                    : filteredOrders.isEmpty
                        ? Center(
                            child: Text(_searchQuery.isNotEmpty
                                ? 'No orders matching "$_searchQuery"'
                                : 'No orders found'))
                        : ListView.builder(
                            itemCount: filteredOrders.length,
                            itemBuilder: (_, i) {
                              final o = filteredOrders[i];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                child: ListTile(
                                  title: Text(o.orderNumber,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (o.customer != null)
                                        Text(o.customer!.name),
                                      Text(o.garmentType,
                                          style: const TextStyle(
                                              color: Colors.grey)),
                                      Row(
                                        children: [
                                          Text(
                                            o.assignedCuttingMaster != null
                                                ? 'CM: ${o.assignedCuttingMaster!.name}'
                                                : 'CM: Unassigned',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: o.assignedCuttingMaster != null
                                                  ? Colors.orange
                                                  : Colors.red,
                                            ),
                                          ),
                                          if (o.assignedCuttingMaster != null) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: o.cuttingStatus == 'Done'
                                                    ? AppColors.successGreen
                                                    : Colors.grey.shade300,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                o.cuttingStatus == 'Done' ? '✓' : '⏳',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: o.cuttingStatus == 'Done'
                                                      ? Colors.white
                                                      : Colors.grey.shade600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      OrderStatusBadge(status: o.status),
                                    ],
                                  ),
                                  onTap: () => context
                                      .push('/admin/orders/${o.id}'),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final String status;
  final bool selected;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = status == 'all'
        ? AppColors.primary
        : AppColors.statusColor(status);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label,
            style: TextStyle(
                fontSize: 11,
                color: selected ? Colors.white : color)),
        selected: selected,
        onSelected: (_) => onTap(),
        backgroundColor: color.withOpacity(0.1),
        selectedColor: color,
        showCheckmark: false,
      ),
    );
  }
}
