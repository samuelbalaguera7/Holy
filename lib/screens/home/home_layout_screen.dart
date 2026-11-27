import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/home_providers.dart';

/// Personalizar Inicio: qué bloques se muestran y en qué orden.
class HomeLayoutScreen extends ConsumerWidget {
  const HomeLayoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final layout = ref.watch(homeLayoutProvider);
    final notifier = ref.read(homeLayoutProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personalizar inicio'),
        actions: [
          TextButton(onPressed: notifier.reset, child: const Text('Restablecer')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              'Activa los bloques que quieres ver. Arrastra desde ≡ para cambiar el orden.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              itemCount: layout.order.length,
              onReorder: notifier.move,
              itemBuilder: (context, i) {
                final section = layout.order[i];
                final visible = !layout.hidden.contains(section);
                return ListTile(
                  key: ValueKey(section),
                  leading: Icon(section.icon),
                  title: Text(section.label),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: visible,
                        onChanged: (v) => notifier.setVisible(section, v),
                      ),
                      ReorderableDragStartListener(
                        index: i,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.drag_handle),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
