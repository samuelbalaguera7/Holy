import 'package:flutter/material.dart';

/// Permite que las pestañas abran el menú lateral de la pantalla principal.
///
/// Cada pestaña tiene su propia barra superior (su propio Scaffold), pero el
/// menú lateral pertenece al Scaffold principal; este widget conecta ambos.
class HomeShellScope extends InheritedWidget {
  const HomeShellScope({
    super.key,
    required this.openDrawer,
    required this.selectTab,
    required super.child,
  });

  final VoidCallback openDrawer;

  /// Cambia de pestaña (0 Inicio, 1 Anotaciones, 2 Biblia, 3 Oraciones).
  final ValueChanged<int> selectTab;

  static HomeShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HomeShellScope>();

  @override
  bool updateShouldNotify(HomeShellScope oldWidget) => false;
}

/// Botón ☰ para la barra superior de cada pestaña.
class DrawerMenuButton extends StatelessWidget {
  const DrawerMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = HomeShellScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();
    return IconButton(
      icon: const Icon(Icons.menu),
      tooltip: 'Menú',
      onPressed: scope.openDrawer,
    );
  }
}
