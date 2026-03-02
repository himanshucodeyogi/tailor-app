import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';

class CuttingMasterBulkAssignScreen extends ConsumerStatefulWidget {
  const CuttingMasterBulkAssignScreen({super.key});

  @override
  ConsumerState<CuttingMasterBulkAssignScreen> createState() =>
      _CuttingMasterBulkAssignScreenState();
}

class _CuttingMasterBulkAssignScreenState
    extends ConsumerState<CuttingMasterBulkAssignScreen> {
  final Set<String> _selectedOrderIds = {};
  String? _selectedTailorId;
  bool _isAssigning = false;
  bool _showUnassignedOnly = true;

  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _tailors = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  String _getId(Map<String, dynamic> obj) {
    return (obj['id'] ?? obj['_id']).toString();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final api = ref.read(apiServiceProvider);
      final results = await Future.wait([
        api.cuttingMasterGet(ApiEndpoints.cuttingMasterDashboard),
        api.cuttingMasterGet(ApiEndpoints.cuttingMasterTailors),
      ]);
      final dashData = results[0] as Map<String, dynamic>;
      final tailorData = results[1] as Map<String, dynamic>;
      setState(() {
        _orders = (dashData['orders'] as List)
            .map((o) => o as Map<String, dynamic>)
            .toList();
        _tailors = (tailorData['tailors'] as List)
            .map((t) => t as Map<String, dynamic>)
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _assignSelected() async {
    if (_selectedOrderIds.isEmpty || _selectedTailorId == null) return;
    setState(() => _isAssigning = true);
    try {
      final api = ref.read(apiServiceProvider);
      final data = await api.cuttingMasterPost(
        ApiEndpoints.cuttingMasterBulkAssignTailor,
        {
          'orderIds': _selectedOrderIds.toList(),
          'tailorId': _selectedTailorId,
        },
      ) as Map<String, dynamic>;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] as String? ?? 'Assigned successfully')),
        );
        setState(() => _selectedOrderIds.clear());
        await _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    if (mounted) setState(() => _isAssigning = false);
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _showUnassignedOnly
        ? _orders.where((o) => o['assignedTailor'] == null).toList()
        : _orders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulk Assign Tailor'),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Error: $_error',
                          style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loadData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Tailor selector + filter
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _selectedTailorId,
                            decoration: const InputDecoration(
                              labelText: 'Select Tailor',
                              border: OutlineInputBorder(),
                            ),
                            items: _tailors
                                .map((t) => DropdownMenuItem(
                                      value: _getId(t),
                                      child: Text(t['name'] as String),
                                    ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedTailorId = v),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              FilterChip(
                                label: Text(_showUnassignedOnly
                                    ? 'Unassigned only'
                                    : 'All orders'),
                                selected: _showUnassignedOnly,
                                onSelected: (v) =>
                                    setState(() => _showUnassignedOnly = v),
                              ),
                              const Spacer(),
                              if (_selectedOrderIds.isNotEmpty)
                                Text('${_selectedOrderIds.length} selected',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Order list
                    Expanded(
                      child: filteredOrders.isEmpty
                          ? const Center(child: Text('No orders found'))
                          : ListView.builder(
                              itemCount: filteredOrders.length,
                              itemBuilder: (_, i) {
                                final order = filteredOrders[i];
                                final orderId = _getId(order);
                                final selected =
                                    _selectedOrderIds.contains(orderId);
                                final customer = order['customer']
                                    as Map<String, dynamic>?;
                                final cuttingStatus =
                                    order['cuttingStatus'] as String? ??
                                        'Pending';
                                final assignedTailor = order['assignedTailor']
                                    as Map<String, dynamic>?;
                                return CheckboxListTile(
                                  value: selected,
                                  onChanged: (v) {
                                    setState(() {
                                      if (v == true) {
                                        _selectedOrderIds.add(orderId);
                                      } else {
                                        _selectedOrderIds.remove(orderId);
                                      }
                                    });
                                  },
                                  title: Text(
                                      order['orderNumber'] as String? ?? '',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (customer != null)
                                        Text(customer['name'] as String),
                                      Text(
                                          order['garmentType'] as String? ?? '',
                                          style: const TextStyle(
                                              color: Colors.grey)),
                                      if (assignedTailor != null)
                                        Text(
                                            'Tailor: ${assignedTailor['name']}',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.blue)),
                                    ],
                                  ),
                                  secondary: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: cuttingStatus == 'Done'
                                          ? AppColors.successGreen
                                          : AppColors.warningAmber,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Cutting $cuttingStatus',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 11),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    // Assign button
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _selectedOrderIds.isNotEmpty &&
                                  _selectedTailorId != null &&
                                  !_isAssigning
                              ? _assignSelected
                              : null,
                          icon: _isAssigning
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.assignment_ind),
                          label: Text(_isAssigning
                              ? 'Assigning...'
                              : 'Assign Selected (${_selectedOrderIds.length})'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
