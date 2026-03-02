import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/inventory_provider.dart';
import '../../../core/constants/app_colors.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(inventoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(inventoryProvider.notifier).loadInventory(),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text(state.error!))
              : state.items.isEmpty
                  ? const Center(child: Text('No inventory items'))
                  : RefreshIndicator(
                      onRefresh: () async =>
                          ref.read(inventoryProvider.notifier).loadInventory(),
                      child: GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: state.items.length,
                        itemBuilder: (_, i) {
                          final item = state.items[i];
                          final isLow = item.isLowStock;
                          return Card(
                            color: isLow ? Colors.red.shade50 : null,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isLow)
                                    const Icon(Icons.warning,
                                        color: AppColors.lowStockRed,
                                        size: 20),
                                  Text(
                                    item.itemName,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${item.quantity}',
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: isLow
                                          ? AppColors.lowStockRed
                                          : AppColors.primary,
                                    ),
                                  ),
                                  Text(item.unit,
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 12)),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => ref
                                              .read(inventoryProvider.notifier)
                                              .decrement(item.id),
                                          style: OutlinedButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(0, 32),
                                          ),
                                          child: const Text('-',
                                              style: TextStyle(fontSize: 18)),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => ref
                                              .read(inventoryProvider.notifier)
                                              .increment(item.id),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(0, 32),
                                          ),
                                          child: const Text('+',
                                              style: TextStyle(fontSize: 18)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    'Min: ${item.lowStockThreshold}',
                                    style: const TextStyle(
                                        fontSize: 10, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
