import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_providers.dart';

/// Bloques que puede mostrar la pantalla de Inicio.
enum HomeSection {
  greeting('Saludo y fecha', Icons.wb_sunny_outlined),
  reading('Continuar leyendo', Icons.menu_book_outlined),
  lastNote('Última anotación', Icons.edit_note),
  learning('Lo que aprendí hoy', Icons.lightbulb_outline),
  commitments('Próximos compromisos', Icons.event_available_outlined),
  fast('Ayuno en curso', Icons.local_fire_department_outlined),
  prayers('Oraciones pendientes', Icons.volunteer_activism_outlined);

  const HomeSection(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Orden de los bloques y cuáles están ocultos.
typedef HomeLayout = ({List<HomeSection> order, Set<HomeSection> hidden});

class HomeLayoutNotifier extends Notifier<HomeLayout> {
  static const _orderKey = 'home_order';
  static const _hiddenKey = 'home_hidden';

  @override
  HomeLayout build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final byName = HomeSection.values.asNameMap();
    final saved = [
      for (final n in prefs.getStringList(_orderKey) ?? const <String>[])
        if (byName[n] != null) byName[n]!,
    ];
    // Bloques nuevos (de versiones nuevas) aparecen en su lugar natural:
    // justo después del bloque que los precede en la lista original.
    final order = [...saved];
    for (var i = 0; i < HomeSection.values.length; i++) {
      final section = HomeSection.values[i];
      if (order.contains(section)) continue;
      final at = i == 0 ? 0 : order.indexOf(HomeSection.values[i - 1]) + 1;
      order.insert(at, section);
    }
    final hidden = {
      for (final n in prefs.getStringList(_hiddenKey) ?? const <String>[])
        if (byName[n] != null) byName[n]!,
    };
    return (order: order, hidden: hidden);
  }

  void _save(HomeLayout layout) {
    state = layout;
    ref.read(sharedPreferencesProvider)
      ..setStringList(_orderKey, [for (final s in layout.order) s.name])
      ..setStringList(_hiddenKey, [for (final s in layout.hidden) s.name]);
  }

  void setVisible(HomeSection section, bool visible) => _save((
        order: state.order,
        hidden: visible
            ? ({...state.hidden}..remove(section))
            : {...state.hidden, section},
      ));

  void move(int from, int to) {
    final order = [...state.order];
    final item = order.removeAt(from);
    order.insert(to > from ? to - 1 : to, item);
    _save((order: order, hidden: state.hidden));
  }

  void reset() => _save((order: HomeSection.values, hidden: const {}));
}

final homeLayoutProvider =
    NotifierProvider<HomeLayoutNotifier, HomeLayout>(HomeLayoutNotifier.new);
