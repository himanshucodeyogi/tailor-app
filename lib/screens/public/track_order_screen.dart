import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/errors/api_exception.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/order/order_status_stepper.dart';
import '../../widgets/order/order_status_badge.dart';

class TrackOrderScreen extends ConsumerStatefulWidget {
  const TrackOrderScreen({super.key});

  @override
  ConsumerState<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends ConsumerState<TrackOrderScreen> {
  final _phoneCtrl = TextEditingController();
  bool _isLoading = false;
  String? _error;
  String? _customerName;
  List<OrderWithShop> _orders = [];

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _track() async {
    if (_phoneCtrl.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _orders = [];
      _customerName = null;
    });

    try {
      final api = ref.read(apiServiceProvider);
      final data = await api.publicPost(ApiEndpoints.trackOrder, {
        'phone': _phoneCtrl.text.trim(),
      });

      // Parse customer
      final customer = data['customer'] as Map<String, dynamic>;
      final customerName = customer['name'] as String;

      // Parse orders
      final ordersData = data['orders'] as List;
      final orders = <OrderWithShop>[];

      for (var orderData in ordersData) {
        try {
          final orderMap = orderData as Map<String, dynamic>;
          final order = Order.fromJson(orderMap);

          // Extract shop data
          ShopData? shopData;
          final shopMap = orderMap['shop'];
          if (shopMap != null && shopMap is Map<String, dynamic>) {
            shopData = ShopData(
              name: shopMap['name']?.toString() ?? '',
              code: shopMap['code']?.toString() ?? '',
              address: shopMap['address']?.toString() ?? '',
              phone: shopMap['phone']?.toString() ?? '',
            );
          }

          orders.add(OrderWithShop(order: order, shop: shopData));
        } catch (e) {
          print('Error parsing order: $e');
        }
      }

      setState(() {
        _customerName = customerName;
        _orders = orders;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _isLoading = false;
      });
      print('Track error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Order'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Enter your mobile number to track your order',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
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
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _track,
                      icon: const Icon(Icons.search),
                      label: const Text('Track Order'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Loading indicator
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),

            // Error message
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
                          child: Text(_error!, style: const TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Orders list
            if (_customerName != null) ...[
              const SizedBox(height: 16),
              Text(
                'Orders for $_customerName',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_orders.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No orders found'),
                  ),
                ),
              ..._orders.map((orderWithShop) => _OrderCard(
                order: orderWithShop.order,
                shop: orderWithShop.shop,
              )),
            ],
          ],
        ),
      ),
    );
  }
}

// Helper classes
class OrderWithShop {
  final Order order;
  final ShopData? shop;

  OrderWithShop({required this.order, this.shop});
}

class ShopData {
  final String name;
  final String code;
  final String address;
  final String phone;

  ShopData({
    required this.name,
    required this.code,
    required this.address,
    required this.phone,
  });
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final ShopData? shop;

  const _OrderCard({required this.order, this.shop});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: isDark ? 0.4 : 0.2),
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

            // Order details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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

            // Ready photo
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
                  errorBuilder: (context, error, stack) => const SizedBox(
                    height: 200,
                    child: Center(
                      child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ],

            // Status stepper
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
