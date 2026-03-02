import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/tailor_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/common/confirmation_dialog.dart';

class TailorListScreen extends ConsumerWidget {
  const TailorListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tailorProvider);

    // Load on first build
    ref.listen(tailorProvider, (_, __) {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.tailors.isEmpty && !state.isLoading) {
        ref.read(tailorProvider.notifier).loadTailors();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tailors'),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(tailorProvider.notifier).loadTailors(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/tailors/new'),
        child: const Icon(Icons.add),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text(state.error!))
              : state.tailors.isEmpty
                  ? const Center(child: Text('No tailors yet'))
                  : ListView.builder(
                      itemCount: state.tailors.length,
                      itemBuilder: (_, i) {
                        final t = state.tailors[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.accent,
                            child: Text(t.name[0].toUpperCase(),
                                style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(t.name),
                          subtitle: Text('@${t.username}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showConfirmationDialog(
                                context,
                                title: 'Delete Tailor',
                                content: 'Delete ${t.name}?',
                              );
                              if (confirm) {
                                await ref
                                    .read(tailorProvider.notifier)
                                    .deleteTailor(t.id);
                              }
                            },
                          ),
                        );
                      },
                    ),
    );
  }
}
