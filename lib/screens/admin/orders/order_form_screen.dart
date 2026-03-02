import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/errors/api_exception.dart';
import '../../../models/order.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/customer_provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/cutting_master_provider.dart';

class OrderFormScreen extends ConsumerStatefulWidget {
  final String? orderId;
  final String? preselectedCustomerId;

  const OrderFormScreen({super.key, this.orderId, this.preselectedCustomerId});

  @override
  ConsumerState<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends ConsumerState<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _advanceCtrl = TextEditingController();

  String? _selectedCustomerId;
  String? _selectedCuttingMasterId;
  String _selectedGarmentType = 'Suit';
  String _selectedStatus = 'Order Placed';
  DateTime? _dueDate;
  bool _isLoading = false;
  bool _isLoadingData = false;
  String? _error;

  bool get isEdit => widget.orderId != null;

  @override
  void initState() {
    super.initState();
    _selectedCustomerId = widget.preselectedCustomerId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(customerProvider.notifier).loadCustomers();
      ref.read(cuttingMasterProvider.notifier).loadCuttingMasters();
      if (isEdit) _loadExisting();
    });
  }

  Future<void> _loadExisting() async {
    setState(() => _isLoadingData = true);
    try {
      final api = ref.read(apiServiceProvider);
      final data =
          await api.adminGet(ApiEndpoints.orderById(widget.orderId!));
      final order =
          Order.fromJson(data['order'] as Map<String, dynamic>);
      _descCtrl.text = order.description;
      _priceCtrl.text = order.price.toStringAsFixed(0);
      _advanceCtrl.text = order.advancePaid.toStringAsFixed(0);
      _selectedGarmentType = order.garmentType;
      _selectedStatus = order.status;
      _dueDate = order.dueDate;
      if (order.customer != null) {
        _selectedCustomerId = order.customer!.id;
      }
      if (order.assignedCuttingMaster != null) {
        _selectedCuttingMasterId = order.assignedCuttingMaster!.id;
      }
    } catch (_) {}
    setState(() => _isLoadingData = false);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomerId == null) {
      setState(() => _error = 'Please select a customer');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final body = {
        'customerId': _selectedCustomerId,
        'garmentType': _selectedGarmentType,
        'description': _descCtrl.text.trim(),
        'price': double.tryParse(_priceCtrl.text) ?? 0,
        'advancePaid': double.tryParse(_advanceCtrl.text) ?? 0,
        'status': _selectedStatus,
        'cuttingMasterId': _selectedCuttingMasterId,
        if (_dueDate != null) 'dueDate': _dueDate!.toIso8601String(),
      };
      if (isEdit) {
        await ref
            .read(orderProvider.notifier)
            .updateOrder(widget.orderId!, body);
      } else {
        await ref.read(orderProvider.notifier).createOrder(body);
      }
      if (mounted) context.pop();
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _advanceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return Scaffold(
        appBar:
            AppBar(title: Text(isEdit ? 'Edit Order' : 'New Order')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final customers = ref.watch(customerProvider).customers;
    final cuttingMasters = ref.watch(cuttingMasterProvider).cuttingMasters;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Order' : 'New Order'),
        leading:
            BackButton(onPressed: () => context.pop()),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8)),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.red)),
              ),
            // Customer dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedCustomerId,
              decoration: const InputDecoration(
                labelText: 'Customer',
                border: OutlineInputBorder(),
              ),
              items: customers
                  .map((c) => DropdownMenuItem(
                      value: c.id,
                      child: Text('${c.name} (${c.phone})')))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _selectedCustomerId = v),
              validator: (v) => v == null ? 'Customer required' : null,
            ),
            const SizedBox(height: 12),
            // Garment type
            DropdownButtonFormField<String>(
              initialValue: _selectedGarmentType,
              decoration: const InputDecoration(
                labelText: 'Garment Type',
                border: OutlineInputBorder(),
              ),
              items: Order.garmentTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _selectedGarmentType = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Price (Rs.)',
                      border: OutlineInputBorder(),
                      prefixText: 'Rs. ',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _advanceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Advance Paid',
                      border: OutlineInputBorder(),
                      prefixText: 'Rs. ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Status
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: Order.statuses
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedStatus = v!),
            ),
            const SizedBox(height: 12),
            // Assign Cutting Master
            DropdownButtonFormField<String>(
              initialValue: _selectedCuttingMasterId,
              decoration: const InputDecoration(
                labelText: 'Assign Cutting Master (optional)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('None'),
                ),
                ...cuttingMasters.map((cm) => DropdownMenuItem(
                    value: cm.id, child: Text(cm.name))),
              ],
              onChanged: (v) => setState(() => _selectedCuttingMasterId = v),
            ),
            const SizedBox(height: 12),
            // Due date picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Due Date'),
              subtitle: Text(_dueDate != null
                  ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                  : 'Not set'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate:
                      DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() => _dueDate = picked);
                }
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Text(isEdit ? 'Update Order' : 'Create Order'),
            ),
          ],
        ),
      ),
    );
  }
}
