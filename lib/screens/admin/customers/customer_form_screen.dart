import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/errors/api_exception.dart';
import '../../../models/customer.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/customer_provider.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  final String? customerId;

  const CustomerFormScreen({super.key, this.customerId});

  @override
  ConsumerState<CustomerFormScreen> createState() =>
      _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final List<_MeasurementBlock> _measurements = [];
  bool _isLoading = false;
  bool _isLoadingData = false;
  String? _error;

  bool get isEdit => widget.customerId != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) _loadExisting();
  }

  Future<void> _loadExisting() async {
    setState(() => _isLoadingData = true);
    try {
      final api = ref.read(apiServiceProvider);
      final data = await api
          .adminGet(ApiEndpoints.customerById(widget.customerId!));
      final customer =
          Customer.fromJson(data['customer'] as Map<String, dynamic>);
      _nameCtrl.text = customer.name;
      _phoneCtrl.text = customer.phone;
      _notesCtrl.text = customer.notes;
      for (final m in customer.measurements) {
        _measurements.add(_MeasurementBlock.fromMeasurement(m));
      }
    } catch (_) {}
    setState(() => _isLoadingData = false);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final body = {
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'notes': _notesCtrl.text.trim(),
        'measurements': _measurements.map((m) => m.toJson()).toList(),
      };
      if (isEdit) {
        await ref
            .read(customerProvider.notifier)
            .updateCustomer(widget.customerId!, body);
      } else {
        await ref.read(customerProvider.notifier).createCustomer(body);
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
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    for (final m in _measurements) {
      m.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return Scaffold(
        appBar: AppBar(
            title: Text(isEdit ? 'Edit Customer' : 'New Customer')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Customer' : 'New Customer'),
        leading: BackButton(
            onPressed: () => context.pop()),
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
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.red)),
              ),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Name required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                hintText: '10-15 digits',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Phone required';
                final clean = v.replaceAll(RegExp(r'\D'), '');
                if (clean.length < 10 || clean.length > 15) {
                  return '10-15 digits required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Measurements',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () => _showAddMeasurementSheet(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Type'),
                ),
              ],
            ),
            ..._measurements.asMap().entries.map((entry) => _MeasurementCardWidget(
                  block: entry.value,
                  onRemove: () => setState(() {
                    entry.value.dispose();
                    _measurements.removeAt(entry.key);
                  }),
                )),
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
                  : Text(isEdit ? 'Update Customer' : 'Create Customer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMeasurementSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => ListView(
        shrinkWrap: true,
        children: [
          const ListTile(
            title: Text('Select Type',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ...Measurement.validTypes.map((t) => ListTile(
                title: Text(t.toUpperCase()),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _measurements.add(_MeasurementBlock(type: t));
                  });
                },
              )),
        ],
      ),
    );
  }
}

class _MeasurementBlock {
  final String type;
  final Map<String, TextEditingController> controllers;
  final TextEditingController notesCtrl;

  _MeasurementBlock({required this.type})
      : controllers = {
          for (final f in Measurement.fields) f: TextEditingController(),
        },
        notesCtrl = TextEditingController();

  factory _MeasurementBlock.fromMeasurement(Measurement m) {
    final b = _MeasurementBlock(type: m.type);
    for (final f in Measurement.fields) {
      final v = m.getField(f);
      if (v != null) b.controllers[f]!.text = v.toString();
    }
    b.notesCtrl.text = m.notes;
    return b;
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'type': type, 'notes': notesCtrl.text};
    for (final f in Measurement.fields) {
      final v = controllers[f]!.text.trim();
      if (v.isNotEmpty) map[f] = double.tryParse(v);
    }
    return map;
  }

  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    notesCtrl.dispose();
  }
}

class _MeasurementCardWidget extends StatelessWidget {
  final _MeasurementBlock block;
  final VoidCallback onRemove;

  const _MeasurementCardWidget(
      {required this.block, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(block.type.toUpperCase(),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary)),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.red, size: 20),
                  onPressed: onRemove,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const Divider(),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: (Measurement.fieldsForType[block.type] ?? Measurement.fields).map((f) {
                return SizedBox(
                  width:
                      (MediaQuery.of(context).size.width - 70) / 2,
                  child: TextField(
                    controller: block.controllers[f],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: '${Measurement.fieldLabels[f] ?? f} (cm)',
                      border: const OutlineInputBorder(),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
