import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/errors/api_exception.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/cutting_master_provider.dart';
import '../../../widgets/order/order_status_badge.dart';

class BulkAssignScreen extends ConsumerStatefulWidget {
  const BulkAssignScreen({super.key});

  @override
  ConsumerState<BulkAssignScreen> createState() => _BulkAssignScreenState();
}

class _BulkAssignScreenState extends ConsumerState<BulkAssignScreen> {
  final Set<String> _selectedOrderIds = {};
  String? _selectedCuttingMasterId;
  bool _isAssigning = false;
  bool _showUnassignedOnly = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderProvider.notifier).loadOrders();
      ref.read(cuttingMasterProvider.notifier).loadCuttingMasters();
    });
  }

  Future<void> _assignSelected() async {
    if (_selectedOrderIds.isEmpty || _selectedCuttingMasterId == null) return;
    setState(() => _isAssigning = true);
    try {
      await ref
          .read(orderProvider.notifier)
          .bulkAssignCuttingMaster(_selectedOrderIds.toList(), _selectedCuttingMasterId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  '${_selectedOrderIds.length} orders assigned successfully')),
        );
        setState(() => _selectedOrderIds.clear());
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
    if (mounted) setState(() => _isAssigning = false);
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    final cmState = ref.watch(cuttingMasterProvider);

    final orders = _showUnassignedOnly
        ? orderState.orders.where((o) => o.assignedCuttingMaster == null).toList()
        : orderState.orders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulk Assign'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          // Cutting Master selector + filter
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedCuttingMasterId,
                  decoration: const InputDecoration(
                    labelText: 'Select Cutting Master',
                    border: OutlineInputBorder(),
                  ),
                  items: cmState.cuttingMasters
                      .map((cm) =>
                          DropdownMenuItem(value: cm.id, child: Text(cm.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCuttingMasterId = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilterChip(
                      label: Text(_showUnassignedOnly
                          ? 'Unassigned only'
                          : 'All orders'),
                      selected: _showUnassignedOnly,
                      onSelected: (v) =>
                          setState(() => _showUnassignedOnly = v),
                    ),
                    const Spacer(),
                    if (_selectedOrderIds.isNotEmpty)
                      Text('${_selectedOrderIds.length} selected',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          // Order list
          Expanded(
            child: orderState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : orders.isEmpty
                    ? const Center(child: Text('No orders found'))
                    : ListView.builder(
                        itemCount: orders.length,
                        itemBuilder: (_, i) {
                          final o = orders[i];
                          final selected = _selectedOrderIds.contains(o.id);
                          return CheckboxListTile(
                            value: selected,
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _selectedOrderIds.add(o.id);
                                } else {
                                  _selectedOrderIds.remove(o.id);
                                }
                              });
                            },
                            title: Text(o.orderNumber,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (o.customer != null) Text(o.customer!.name),
                                Text(o.garmentType,
                                    style:
                                        const TextStyle(color: Colors.grey)),
                                if (o.assignedCuttingMaster != null)
                                  Text('Cutting Master: ${o.assignedCuttingMaster!.name}',
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.orange)),
                              ],
                            ),
                            secondary: OrderStatusBadge(status: o.status),
                          );
                        },
                      ),
          ),
          // Assign button
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _selectedOrderIds.isNotEmpty &&
                        _selectedCuttingMasterId != null &&
                        !_isAssigning
                    ? _assignSelected
                    : null,
                icon: _isAssigning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.assignment_ind),
                label: Text(_isAssigning
                    ? 'Assigning...'
                    : 'Assign Selected (${_selectedOrderIds.length})'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
