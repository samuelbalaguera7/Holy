import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/home_shell_scope.dart';
import '../../data/database/app_database.dart';
import '../../models/enums.dart';
import '../../providers/prayer_providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/prayer/prayer_tile.dart';
import 'prayer_screen.dart';

/// Pestaña Oración: peticiones pendientes y respondidas.
class PrayerHomeScreen extends ConsumerWidget {
  const PrayerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(prayersProvider(PrayerStatus.pending));
    final answered = ref.watch(prayersProvider(PrayerStatus.answered));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: const DrawerMenuButton(),
          title: const Text('Oraciones'),
          bottom: TabBar(
            tabs: [
              Tab(text: _label('Pendientes', pending)),
              Tab(text: _label('Respondidas', answered)),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _open(context),
          icon: const Icon(Icons.add),
          label: const Text('Nueva petición'),
        ),
        body: TabBarView(
          children: [
            _PrayerList(
              prayers: pending,
              emptyMessage: 'No tienes peticiones pendientes. '
                  'Toca "Nueva petición" para agregar una.',
            ),
            _PrayerList(
              prayers: answered,
              emptyMessage: 'Aquí aparecerán las oraciones respondidas, '
                  'con la fecha y el testimonio de cada una.',
            ),
          ],
        ),
      ),
    );
  }

  /// "Pendientes (3)"
  String _label(String text, AsyncValue<List<PrayerRequest>> prayers) =>
      switch (prayers) {
        AsyncData(:final value) when value.isNotEmpty =>
          '$text (${value.length})',
        _ => text,
      };
}

void _open(BuildContext context, {int? prayerId}) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => PrayerScreen(prayerId: prayerId)),
  );
}

class _PrayerList extends StatelessWidget {
  const _PrayerList({required this.prayers, required this.emptyMessage});

  final AsyncValue<List<PrayerRequest>> prayers;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return prayers.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) {
        if (list.isEmpty) {
          return EmptyState(emptyMessage, icon: Icons.volunteer_activism_outlined);
        }
        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: list.length,
          separatorBuilder: (context, i) => const Divider(height: 1, indent: 16),
          itemBuilder: (context, i) => PrayerTile(
            prayer: list[i],
            onTap: () => _open(context, prayerId: list[i].id),
          ),
        );
      },
    );
  }
}
