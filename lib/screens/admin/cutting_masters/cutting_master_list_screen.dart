import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/cutting_master_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/common/confirmation_dialog.dart';

class CuttingMasterListScreen extends ConsumerWidget {
  const CuttingMasterListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cuttingMasterProvider);

    ref.listen(cuttingMasterProvider, (_, __) {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.cuttingMasters.isEmpty && !state.isLoading) {
        ref.read(cuttingMasterProvider.notifier).loadCuttingMasters();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cutting Masters'),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(cuttingMasterProvider.notifier).loadCuttingMasters(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/cutting-masters/new'),
        child: const Icon(Icons.add),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text(state.error!))
              : state.cuttingMasters.isEmpty
                  ? const Center(child: Text('No cutting masters yet'))
                  : ListView.builder(
                      itemCount: state.cuttingMasters.length,
                      itemBuilder: (_, i) {
                        final cm = state.cuttingMasters[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.warningAmber,
                            child: Text(cm.name[0].toUpperCase(),
                                style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(cm.name),
                          subtitle: Text('@${cm.username}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showConfirmationDialog(
                                context,
                                title: 'Delete Cutting Master',
                                content: 'Delete ${cm.name}?',
                              );
                              if (confirm) {
                                await ref
                                    .read(cuttingMasterProvider.notifier)
                                    .deleteCuttingMaster(cm.id);
                              }
                            },
                          ),
                        );
                      },
                    ),
    );
  }
}
