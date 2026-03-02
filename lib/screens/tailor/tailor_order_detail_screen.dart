import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../models/customer.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../services/cloudinary_service.dart';
import '../../widgets/order/order_status_badge.dart';
import '../../widgets/order/order_status_stepper.dart';

final _tailorOrderProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  final api = ref.watch(apiServiceProvider);
  return await api.tailorGet(ApiEndpoints.tailorOrder(id))
      as Map<String, dynamic>;
});

class TailorOrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const TailorOrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(_tailorOrderProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Detail'),
        leading:
            BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(_tailorOrderProvider(orderId)),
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
                // Status
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Progress',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        OrderStatusStepper(
                          currentStatus: order.status,
                          currentIndex: order.statusIndex,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _showStatusSheet(
                                    context, ref, order),
                                icon: const Icon(Icons.update),
                                label: const Text('Update Status'),
                              ),
                            ),
                            if (measurements.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _showMeasurementsDialog(
                                      context, measurements),
                                  icon: const Icon(Icons.straighten),
                                  label:
                                      const Text('View Measurements'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.accent,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Pending approval banner
                if (order.pendingApproval) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.hourglass_top, color: Colors.orange.shade700),
                              const SizedBox(width: 8),
                              Text('Awaiting Owner Verification',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange.shade700)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Photo submitted for Ready for Pickup. Owner will verify and approve.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          if (order.pendingReadyPhoto != null) ...[
                            const SizedBox(height: 8),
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
                        ],
                      ),
                    ),
                  ),
                ],
                // Ready photo
                if (order.readyPhotoUrl != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Ready Photo',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              order.readyPhotoUrl!,
                              width: double.infinity,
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
                    final fields = Measurement.fieldsForType[type] ?? Measurement.fields;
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
                                                Measurement.fieldLabels[f] ?? f,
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

  void _showMeasurementsDialog(
      BuildContext context, List<dynamic> measurements) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Customer Measurements'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: measurements.map((m) {
              final mData = m as Map<String, dynamic>;
              final type = mData['type'] as String;
              final fields = Measurement.fieldsForType[type] ?? Measurement.fields;
              final activeFields =
                  fields.where((f) => mData[f] != null).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (mData['type'] as String).toUpperCase(),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                  ),
                  const SizedBox(height: 4),
                  if (activeFields.isNotEmpty)
                    Table(
                      border: TableBorder.all(
                          color: Colors.grey.shade300),
                      children: activeFields
                          .map((f) => TableRow(children: [
                                Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Text(
                                      Measurement.fieldLabels[f] ?? f,
                                      style: const TextStyle(
                                          fontSize: 13)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Text('${mData[f]} cm',
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight:
                                              FontWeight.w500)),
                                ),
                              ]))
                          .toList(),
                    ),
                  if ((mData['notes'] as String? ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('Note: ${mData['notes']}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                    ),
                  const SizedBox(height: 12),
                ],
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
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
          children: [
            const Text('Update Status',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...Order.statuses.map((s) {
              final isReadyDisabled =
                  s == 'Ready for Pickup' && order.pendingApproval;
              return ListTile(
                leading: CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.statusColor(s),
                ),
                title: Text(s),
                subtitle: isReadyDisabled
                    ? const Text('Pending owner approval',
                        style: TextStyle(color: Colors.orange, fontSize: 12))
                    : null,
                trailing:
                    s == order.status ? const Icon(Icons.check) : null,
                enabled: !isReadyDisabled,
                onTap: isReadyDisabled
                    ? null
                    : () async {
                        Navigator.pop(context);
                        if (s == 'Ready for Pickup') {
                          _pickAndUploadPhoto(context, ref, order);
                        } else {
                          final api = ref.read(apiServiceProvider);
                          await api.tailorPatch(
                              ApiEndpoints.tailorOrderStatus(order.id),
                              {'status': s});
                          ref.invalidate(_tailorOrderProvider(order.id));
                        }
                      },
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadPhoto(
      BuildContext context, WidgetRef ref, Order order) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Take Photo of Ready Order',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Photo is required for Ready for Pickup status',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primary),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null || !context.mounted) return;

    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, imageQuality: 80);
    if (file == null || !context.mounted) return;

    // Show uploading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Uploading photo...'),
          ],
        ),
      ),
    );

    try {
      final photoUrl = await CloudinaryService.uploadImage(file);

      if (!context.mounted) return;
      Navigator.pop(context); // close uploading dialog

      final api = ref.read(apiServiceProvider);
      await api.tailorPatch(
        ApiEndpoints.tailorOrderStatus(order.id),
        {'status': 'Ready for Pickup', 'readyPhotoUrl': photoUrl},
      );
      ref.invalidate(_tailorOrderProvider(order.id));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo submitted — awaiting owner approval')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // close uploading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to upload photo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
