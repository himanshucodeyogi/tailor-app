import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/customer.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/customer_provider.dart';
import '../../../widgets/common/confirmation_dialog.dart';
import '../../../widgets/order/order_status_badge.dart';

final _customerDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  final api = ref.watch(apiServiceProvider);
  return await api.adminGet(ApiEndpoints.customerById(id))
      as Map<String, dynamic>;
});

class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;
  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(_customerDetailProvider(customerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Profile'),
        leading:
            BackButton(onPressed: () => context.pop()),
        actions: [
          detailAsync.whenOrNull(
                data: (_) => IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () =>
                      context.push('/admin/customers/$customerId/edit'),
                ),
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) {
          final customer = Customer.fromJson(
              data['customer'] as Map<String, dynamic>);
          final orders = data['orders'] as List;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: AppColors.primary,
                            child: Text(customer.name[0].toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 22)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(customer.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18)),
                                Text(customer.phone,
                                    style: const TextStyle(
                                        color: Colors.grey)),
                              ],
                            ),
                          ),
                        ]),
                        if (customer.notes.isNotEmpty) ...[
                          const Divider(),
                          Text(customer.notes),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Measurements
                if (customer.measurements.isNotEmpty) ...[
                  const Text('Measurements',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...customer.measurements.map((m) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.type.toUpperCase(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 12,
                                runSpacing: 4,
                                children: (Measurement.fieldsForType[m.type] ?? Measurement.fields)
                                    .where((f) => m.getField(f) != null)
                                    .map((f) => Text(
                                        '${Measurement.fieldLabels[f] ?? f}: ${m.getField(f)} cm'))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 12),
                ],
                // Orders
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Orders',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    TextButton.icon(
                      onPressed: () => context.push(
                          '/admin/orders/new?customerId=$customerId'),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('New Order'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (orders.isEmpty)
                  const Text('No orders yet',
                      style: TextStyle(color: Colors.grey)),
                ...orders.map((o) {
                  final order = o as Map<String, dynamic>;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: ListTile(
                      title: Text(order['orderNumber'] as String),
                      subtitle: Text(order['garmentType'] as String),
                      trailing: OrderStatusBadge(
                          status: order['status'] as String),
                      onTap: () =>
                          context.push('/admin/orders/${order['id']}'),
                    ),
                  );
                }),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final confirm = await showConfirmationDialog(
                        context,
                        title: 'Delete Customer',
                        content:
                            'Delete ${customer.name}? This will also delete all their orders.',
                      );
                      if (confirm && context.mounted) {
                        await ref
                            .read(customerProvider.notifier)
                            .deleteCustomer(customerId);
                        if (context.mounted) {
                          context.pop();
                        }
                      }
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text('Delete Customer',
                        style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
