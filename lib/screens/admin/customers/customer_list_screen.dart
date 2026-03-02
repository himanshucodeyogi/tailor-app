import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/customer_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/common/confirmation_dialog.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() =>
      _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(customerProvider.notifier).loadCustomers();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/customers/new'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by phone number...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref
                              .read(customerProvider.notifier)
                              .loadCustomers();
                        },
                      )
                    : null,
              ),
              onSubmitted: (v) =>
                  ref.read(customerProvider.notifier).loadCustomers(phone: v),
            ),
          ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(child: Text(state.error!))
                    : state.customers.isEmpty
                        ? const Center(child: Text('No customers found'))
                        : ListView.builder(
                            itemCount: state.customers.length,
                            itemBuilder: (_, i) {
                              final c = state.customers[i];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.primary,
                                  child: Text(c.name[0].toUpperCase(),
                                      style: const TextStyle(
                                          color: Colors.white)),
                                ),
                                title: Text(c.name),
                                subtitle: Text(c.phone),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () => context.push(
                                          '/admin/customers/${c.id}/edit'),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () async {
                                        final confirm =
                                            await showConfirmationDialog(
                                          context,
                                          title: 'Delete Customer',
                                          content:
                                              'Delete ${c.name}? This will also delete all their orders.',
                                        );
                                        if (confirm && context.mounted) {
                                          await ref
                                              .read(customerProvider.notifier)
                                              .deleteCustomer(c.id);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                onTap: () => context
                                    .push('/admin/customers/${c.id}'),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
