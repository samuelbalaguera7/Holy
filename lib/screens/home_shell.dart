import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/commitment_providers.dart';
import '../providers/repository_providers.dart';
import '../services/shared_file_service.dart';

import '../widgets/app_drawer.dart';
import '../widgets/home_shell_scope.dart';
import 'bible/bible_home_screen.dart';
import 'home/home_screen.dart';
import 'notes/notes_home_screen.dart';
import 'notes/shared_note_screen.dart';
import 'prayer/prayer_home_screen.dart';

/// Estructura principal: barra inferior con Inicio | Anotaciones | Biblia | Oraciones
/// y el menú lateral con el resto de las opciones.
///
/// IndexedStack mantiene viva cada pestaña: al volver, sigue donde estaba.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Vuelve a programar los recordatorios pendientes (por si se reinstaló
    // la app o se restauró un respaldo). Son pocos: no retrasa el inicio.
    Future.microtask(() async {
      final service = ref.read(reminderServiceProvider);
      final pending =
          await ref.read(commitmentRepositoryProvider).withPendingReminders();
      await service.syncAll(pending);
    });
    // Notas recibidas en archivos .holy (al abrir la app con uno, o con la
    // app ya abierta). Se espera al primer cuadro para poder navegar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SharedFileService.listen((content) {
        if (mounted) openSharedNote(context, content);
      });
    });
  }

  static const _pages = <Widget>[
    HomeScreen(),
    NotesHomeScreen(),
    BibleHomeScreen(),
    PrayerHomeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return HomeShellScope(
      openDrawer: () => _scaffoldKey.currentState?.openDrawer(),
      selectTab: (i) => setState(() => _index = i),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const AppDrawer(),
        // Franja del borde izquierdo desde la que se puede deslizar.
        drawerEdgeDragWidth: 32,
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _pages.length; i++)
              _TabFade(active: i == _index, child: _pages[i]),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.edit_note_outlined),
              selectedIcon: Icon(Icons.edit_note),
              label: 'Anotaciones',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Biblia',
            ),
            NavigationDestination(
              icon: Icon(Icons.volunteer_activism_outlined),
              selectedIcon: Icon(Icons.volunteer_activism),
              label: 'Oraciones',
            ),
          ],
        ),
      ),
    );
  }
}

/// Fundido breve al entrar a una pestaña.
///
/// RENDIMIENTO: IndexedStack conserva las pestañas vivas (no se recargan) y
/// solo la pestaña que aparece anima su opacidad durante 180 ms.
class _TabFade extends StatefulWidget {
  const _TabFade({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );

  @override
  void didUpdateWidget(_TabFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
        child: widget.child,
      );
}
