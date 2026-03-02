import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/errors/api_exception.dart';
import '../../models/customer.dart';
import '../../providers/auth_provider.dart';

class EditMeasurementsScreen extends ConsumerStatefulWidget {
  final String customerId;

  const EditMeasurementsScreen({super.key, required this.customerId});

  @override
  ConsumerState<EditMeasurementsScreen> createState() =>
      _EditMeasurementsScreenState();
}

class _EditMeasurementsScreenState
    extends ConsumerState<EditMeasurementsScreen> {
  // Each entry: { 'type': string, 'controllers': Map<field, TextEditingController>, 'notesCtrl': TextEditingController }
  final List<_MeasurementEntry> _entries = [];
  bool _isLoading = false;
  String? _error;
  bool _initialLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadCustomer();
  }

  Future<void> _loadCustomer() async {
    // Measurements are pre-populated by the caller via initial entries.
    // Nothing to load here — screen starts empty and user adds types.
    setState(() => _initialLoaded = true);
  }

  void _addEntry(String type) {
    setState(() {
      _entries.add(_MeasurementEntry(type: type));
    });
  }

  void _removeEntry(int index) {
    setState(() {
      _entries[index].dispose();
      _entries.removeAt(index);
    });
  }

  Future<void> _save() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final measurements = _entries.map((e) => e.toJson()).toList();
      final api = ref.read(apiServiceProvider);
      await api.tailorPut(
        ApiEndpoints.tailorMeasurements(widget.customerId),
        {'measurements': measurements},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Measurements saved!')),
        );
        context.pop();
      }
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Measurements'),
        leading: BackButton(
            onPressed: () => Navigator.of(context).pop()),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: !_initialLoaded
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_error != null)
                  Container(
                    width: double.infinity,
                    color: Colors.red.shade50,
                    padding: const EdgeInsets.all(8),
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ..._entries.asMap().entries.map((entry) =>
                          _MeasurementCard(
                            key: ValueKey(entry.key),
                            entry: entry.value,
                            index: entry.key,
                            onRemove: () => _removeEntry(entry.key),
                          )),
                      const SizedBox(height: 16),
                      _AddTypeButton(onAdd: _addEntry),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _MeasurementEntry {
  String type;
  final Map<String, TextEditingController> controllers;
  final TextEditingController notesCtrl;

  _MeasurementEntry({required this.type})
      : controllers = {
          for (final f in Measurement.fields)
            f: TextEditingController(),
        },
        notesCtrl = TextEditingController();

  factory _MeasurementEntry.fromMeasurement(Measurement m) {
    final entry = _MeasurementEntry(type: m.type);
    for (final f in Measurement.fields) {
      final v = m.getField(f);
      if (v != null) {
        entry.controllers[f]!.text = v.toString();
      }
    }
    entry.notesCtrl.text = m.notes;
    return entry;
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'type': type, 'notes': notesCtrl.text};
    for (final f in Measurement.fields) {
      final val = controllers[f]!.text.trim();
      if (val.isNotEmpty) {
        map[f] = double.tryParse(val);
      }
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

class _MeasurementCard extends StatelessWidget {
  final _MeasurementEntry entry;
  final int index;
  final VoidCallback onRemove;

  const _MeasurementCard({
    super.key,
    required this.entry,
    required this.index,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.type.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    fontSize: 14,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: onRemove,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const Divider(),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: (Measurement.fieldsForType[entry.type] ?? Measurement.fields).map((f) {
                return SizedBox(
                  width: (MediaQuery.of(context).size.width - 60) / 2,
                  child: TextField(
                    controller: entry.controllers[f],
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    decoration: InputDecoration(
                      labelText: '${Measurement.fieldLabels[f] ?? f} (cm)',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                      isDense: true,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: entry.notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                isDense: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTypeButton extends StatelessWidget {
  final void Function(String) onAdd;

  const _AddTypeButton({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => showModalBottomSheet(
        context: context,
        builder: (_) => ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text('Select Garment Type',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ...Measurement.validTypes.map((t) => ListTile(
                  title: Text(t.toUpperCase()),
                  onTap: () {
                    Navigator.pop(context);
                    onAdd(t);
                  },
                )),
          ],
        ),
      ),
      icon: const Icon(Icons.add),
      label: const Text('Add Measurement Type'),
    );
  }
}
