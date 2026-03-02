import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../models/customer.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/order/order_status_badge.dart';

final _cuttingMasterOrderProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  final api = ref.watch(apiServiceProvider);
  return await api.cuttingMasterGet(ApiEndpoints.cuttingMasterOrder(id))
      as Map<String, dynamic>;
});

class CuttingMasterOrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const CuttingMasterOrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(_cuttingMasterOrderProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Detail'),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.invalidate(_cuttingMasterOrderProvider(orderId)),
          ),
        ],
      ),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) {
          final orderData = data['order'] as Map<String, dynamic>;
          final order = Order.fromJson(orderData);
          final customer = orderData['customer'] as Map<String, dynamic>?;
          final measurements =
              customer?['measurements'] as List<dynamic>? ?? [];
          final cuttingStatus =
              orderData['cuttingStatus'] as String? ?? 'Pending';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(order.orderNumber,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                            OrderStatusBadge(status: order.status),
                          ],
                        ),
                        if (customer != null) ...[
                          const SizedBox(height: 8),
                          Text(customer['name'] as String,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          Text(customer['phone'] as String,
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Cutting Status Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cutting Status',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              cuttingStatus == 'Done'
                                  ? Icons.check_circle
                                  : Icons.hourglass_top,
                              color: cuttingStatus == 'Done'
                                  ? AppColors.successGreen
                                  : AppColors.warningAmber,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Cutting $cuttingStatus',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: cuttingStatus == 'Done'
                                    ? AppColors.successGreen
                                    : AppColors.warningAmber,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _toggleCuttingStatus(
                                context, ref, cuttingStatus),
                            icon: Icon(cuttingStatus == 'Done'
                                ? Icons.undo
                                : Icons.check),
                            label: Text(cuttingStatus == 'Done'
                                ? 'Mark as Pending'
                                : 'Mark as Done'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Tailor Assignment Card (visible when cutting is Done)
                if (cuttingStatus == 'Done') ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Assign Tailor',
                              style:
                                  TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text(
                            'Cutting is complete. Forward this order to a tailor for stitching.',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _showTailorSheet(context, ref),
                              icon: const Icon(Icons.person_add),
                              label: const Text('Assign Tailor'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                // Order details
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Order Details',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const Divider(),
                        _Row('Garment', order.garmentType),
                        if (order.dueDate != null)
                          _Row('Due Date',
                              '${order.dueDate!.day}/${order.dueDate!.month}/${order.dueDate!.year}'),
                        if (order.description.isNotEmpty) ...[
                          const Divider(),
                          Text(order.description),
                        ],
                      ],
                    ),
                  ),
                ),
                // Measurements Table
                if (measurements.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Customer Measurements',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...measurements.map((m) {
                    final mData = m as Map<String, dynamic>;
                    final type = mData['type'] as String;
                    final fields =
                        Measurement.fieldsForType[type] ?? Measurement.fields;
                    final activeFields =
                        fields.where((f) => mData[f] != null).toList();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (mData['type'] as String).toUpperCase(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary),
                            ),
                            const SizedBox(height: 8),
                            if (activeFields.isNotEmpty)
                              Table(
                                border: TableBorder.all(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                columnWidths: const {
                                  0: FlexColumnWidth(1),
                                  1: FlexColumnWidth(1),
                                },
                                children: [
                                  TableRow(
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.1),
                                    ),
                                    children: const [
                                      Padding(
                                        padding: EdgeInsets.all(8),
                                        child: Text('Measurement',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13)),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.all(8),
                                        child: Text('Value',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13)),
                                      ),
                                    ],
                                  ),
                                  ...activeFields.map((f) => TableRow(
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsets.all(8),
                                            child: Text(
                                                Measurement.fieldLabels[f] ??
                                                    f,
                                                style: const TextStyle(
                                                    fontSize: 13)),
                                          ),
                                          Padding(
                                            padding:
                                                const EdgeInsets.all(8),
                                            child: Text(
                                                '${mData[f]} cm',
                                                style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                        ],
                                      )),
                                ],
                              ),
                            if ((mData['notes'] as String? ?? '')
                                .isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Note: ${mData['notes']}',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 12),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _toggleCuttingStatus(
      BuildContext context, WidgetRef ref, String currentStatus) async {
    final newStatus = currentStatus == 'Done' ? 'Pending' : 'Done';

    // When marking as Done, also update order status to "Cutting"
    // When marking as Pending, move back to "Order Placed"
    final orderStatus = newStatus == 'Done' ? 'Cutting' : 'Order Placed';

    try {
      final api = ref.read(apiServiceProvider);
      await api.cuttingMasterPatch(
        ApiEndpoints.cuttingMasterOrderCuttingStatus(orderId),
        {
          'cuttingStatus': newStatus,
          'status': orderStatus,
        },
      );
      ref.invalidate(_cuttingMasterOrderProvider(orderId));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cutting status updated to $newStatus'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showTailorSheet(BuildContext context, WidgetRef ref) {
    final api = ref.read(apiServiceProvider);
    showModalBottomSheet(
      context: context,
      builder: (_) => FutureBuilder(
        future: api.cuttingMasterGet(ApiEndpoints.cuttingMasterTailors),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: Text('Error: ${snapshot.error}')),
            );
          }
          final tailors =
              (snapshot.data['tailors'] as List?) ?? [];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Assign Tailor',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (tailors.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: Text('No tailors available')),
                  ),
                ...tailors.map((t) {
                  final tailor = t as Map<String, dynamic>;
                  final name = tailor['name'] as String;
                  final tailorId = tailor['id'] as String? ??
                      tailor['_id'] as String;
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.primary,
                      child: Text(name[0],
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                    ),
                    title: Text(name),
                    onTap: () async {
                      Navigator.pop(context);
                      try {
                        await api.cuttingMasterPatch(
                          ApiEndpoints
                              .cuttingMasterOrderAssignTailor(orderId),
                          {
                            'tailorId': tailorId,
                            'status': 'In Stitching',
                          },
                        );
                        ref.invalidate(
                            _cuttingMasterOrderProvider(orderId));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                    Text('Assigned to $name'),
                                backgroundColor: Colors.green),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Failed to assign: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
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

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
