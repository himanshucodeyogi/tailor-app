import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/order.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/cutting_master_provider.dart';
import '../../../widgets/common/confirmation_dialog.dart';
import '../../../widgets/order/order_status_badge.dart';
import '../../../widgets/order/order_status_stepper.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(_orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.invalidate(_orderDetailProvider(orderId)),
          ),
          orderAsync.whenOrNull(
                data: (data) => IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () =>
                      context.push('/admin/orders/$orderId/edit'),
                ),
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: orderAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) {
          final order = Order.fromJson(data['order'] as Map<String, dynamic>);
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(_orderDetailProvider(orderId));
            },
            child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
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
                                    fontSize: 16)),
                            OrderStatusBadge(status: order.status),
                          ],
                        ),
                        if (order.customer != null) ...[
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.person, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(order.customer!.name),
                          ]),
                          Row(children: [
                            const Icon(Icons.phone, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(order.customer!.phone),
                          ]),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.content_cut, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              order.assignedCuttingMaster != null
                                  ? 'Cutting Master: ${order.assignedCuttingMaster!.name}'
                                  : 'Cutting Master: Unassigned',
                              style: TextStyle(
                                color: order.assignedCuttingMaster != null
                                    ? null
                                    : Colors.red,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () =>
                                  _showCuttingMasterSheet(context, ref, order),
                              child: Text(order.assignedCuttingMaster != null
                                  ? 'Reassign'
                                  : 'Assign'),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.content_cut, size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              const Text('Cutting Status: '),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: order.cuttingStatus == 'Done'
                                      ? AppColors.successGreen.withValues(alpha: 0.1)
                                      : AppColors.warningAmber.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: order.cuttingStatus == 'Done'
                                        ? AppColors.successGreen
                                        : AppColors.warningAmber,
                                  ),
                                ),
                                child: Text(
                                  order.cuttingStatus,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: order.cuttingStatus == 'Done'
                                        ? AppColors.successGreen
                                        : AppColors.warningAmber,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.person, size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                order.assignedTailor != null
                                    ? 'Tailor: ${order.assignedTailor!.name}'
                                    : 'Tailor: Not assigned yet',
                                style: TextStyle(
                                  color: order.assignedTailor != null
                                      ? null
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Status Stepper
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Order Progress',
                            style: TextStyle(
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        OrderStatusStepper(
                          currentStatus: order.status,
                          currentIndex: order.statusIndex,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _showStatusSheet(context, ref, order),
                            icon: const Icon(Icons.update),
                            label: const Text('Update Status'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Pending Approval Section
                if (order.pendingApproval) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.hourglass_top,
                                  color: Colors.orange.shade700),
                              const SizedBox(width: 8),
                              Text('Pending Ready for Pickup Approval',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange.shade700)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tailor has submitted a photo for verification.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          if (order.pendingReadyPhoto != null) ...[
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                order.pendingReadyPhoto!,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return const SizedBox(
                                    height: 200,
                                    child: Center(
                                        child: CircularProgressIndicator()),
                                  );
                                },
                                errorBuilder: (context, error, stack) =>
                                    const SizedBox(
                                  height: 200,
                                  child: Center(
                                      child: Icon(Icons.broken_image,
                                          size: 48, color: Colors.grey)),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    await ref
                                        .read(orderProvider.notifier)
                                        .approveReady(order.id, false);
                                    ref.invalidate(
                                        _orderDetailProvider(order.id));
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text('Rejected')));
                                    }
                                  },
                                  icon: const Icon(Icons.close,
                                      color: Colors.red),
                                  label: const Text('Reject',
                                      style: TextStyle(color: Colors.red)),
                                  style: OutlinedButton.styleFrom(
                                      side:
                                          const BorderSide(color: Colors.red)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    await ref
                                        .read(orderProvider.notifier)
                                        .approveReady(order.id, true);
                                    ref.invalidate(
                                        _orderDetailProvider(order.id));
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Approved — Ready for Pickup')));
                                    }
                                  },
                                  icon: const Icon(Icons.check),
                                  label: const Text('Approve'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.successGreen,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                // Details Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Order Details',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const Divider(),
                        _DetailRow('Garment Type', order.garmentType),
                        _DetailRow('Total Price',
                            'Rs. ${order.price.toStringAsFixed(0)}'),
                        _DetailRow('Advance Paid',
                            'Rs. ${order.advancePaid.toStringAsFixed(0)}'),
                        _DetailRow('Balance Due',
                            'Rs. ${order.balanceDue.toStringAsFixed(0)}',
                            valueColor: order.balanceDue > 0
                                ? Colors.red
                                : AppColors.successGreen),
                        if (order.dueDate != null)
                          _DetailRow('Due Date',
                              '${order.dueDate!.day}/${order.dueDate!.month}/${order.dueDate!.year}'),
                        if (order.description.isNotEmpty) ...[
                          const Divider(),
                          const Text('Description',
                              style:
                                  TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(order.description),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final confirm = await showConfirmationDialog(
                        context,
                        title: 'Delete Order',
                        content:
                            'Delete order ${order.orderNumber}? This cannot be undone.',
                      );
                      if (confirm && context.mounted) {
                        await ref
                            .read(orderProvider.notifier)
                            .deleteOrder(orderId);
                        if (context.mounted) context.pop();
                      }
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text('Delete Order',
                        style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red)),
                  ),
                ),
              ],
            ),
          ),
          );
        },
      ),
    );
  }

  void _showCuttingMasterSheet(BuildContext context, WidgetRef ref, Order order) {
    ref.read(cuttingMasterProvider.notifier).loadCuttingMasters();
    showModalBottomSheet(
      context: context,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          final cmState = ref.watch(cuttingMasterProvider);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Assign Cutting Master',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (cmState.isLoading)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  ListTile(
                    leading: const CircleAvatar(
                      radius: 12,
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.close, size: 14, color: Colors.white),
                    ),
                    title: const Text('Unassign'),
                    trailing: order.assignedCuttingMaster == null
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () async {
                      Navigator.pop(context);
                      await ref
                          .read(orderProvider.notifier)
                          .assignCuttingMaster(order.id, null);
                      ref.invalidate(_orderDetailProvider(order.id));
                    },
                  ),
                  ...cmState.cuttingMasters.map((cm) => ListTile(
                        leading: CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.warningAmber,
                          child: Text(cm.name[0],
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12)),
                        ),
                        title: Text(cm.name),
                        trailing: order.assignedCuttingMaster?.id == cm.id
                            ? const Icon(Icons.check)
                            : null,
                        onTap: () async {
                          Navigator.pop(context);
                          await ref
                              .read(orderProvider.notifier)
                              .assignCuttingMaster(order.id, cm.id);
                          ref.invalidate(_orderDetailProvider(order.id));
                        },
                      )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _showStatusSheet(BuildContext context, WidgetRef ref, Order order) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Update Status',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...Order.statuses.map((s) => ListTile(
                  leading: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.statusColor(s),
                  ),
                  title: Text(s),
                  trailing:
                      s == order.status ? const Icon(Icons.check) : null,
                  onTap: () async {
                    Navigator.pop(context);
                    await ref
                        .read(orderProvider.notifier)
                        .updateStatus(order.id, s);
                    ref.invalidate(_orderDetailProvider(order.id));
                  },
                )),
          ],
        ),
      ),
    );
  }
}

final _orderDetailProvider =
    FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, id) async {
  final api = ref.watch(apiServiceProvider);
  return await api.adminGet(ApiEndpoints.orderById(id))
      as Map<String, dynamic>;
});

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w500, color: valueColor)),
        ],
      ),
    );
  }
}
