import 'package:flutter/material.dart';

import '../screens/books/my_books_screen.dart';
import '../screens/commentary/commentary_screens.dart';
import '../screens/more/dictionary_screen.dart';
import '../screens/more/favorites_screen.dart';
import '../screens/more/highlights_screen.dart';
import '../screens/more/settings_screen.dart';
import '../screens/notes/calendar_screen.dart';

/// Menú lateral izquierdo: se abre con el botón ☰ o deslizando desde el
/// borde izquierdo. Reemplaza la antigua pestaña "Más".
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                children: [
                  Image.asset('assets/data/holy_logo.png', width: 56, height: 56),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Holy', style: theme.textTheme.headlineSmall),
                        Text(
                          'Biblia, anotaciones y oración',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            _item(context, Icons.local_library_outlined, 'Mis libros',
                const MyBooksScreen()),
            _item(context, Icons.auto_stories_outlined, 'Comentarios Bíblicos',
                const CommentaryHomeScreen()),
            _item(context, Icons.translate, 'Diccionario',
                const DictionaryScreen()),
            _item(context, Icons.calendar_month_outlined, 'Calendario',
                const CalendarScreen()),
            _item(context, Icons.star_outline, 'Favoritos',
                const FavoritesScreen()),
            _item(context, Icons.format_color_fill, 'Resaltados',
                const HighlightsScreen()),
            const Divider(),
            _item(context, Icons.settings_outlined, 'Ajustes',
                const SettingsScreen()),
          ],
        ),
      ),
    );
  }

  /// [screen] null = opción aún no disponible.
  Widget _item(BuildContext context, IconData icon, String label,
      Widget? screen, {String? subtitle}) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: subtitle == null ? null : Text(subtitle),
      enabled: screen != null,
      onTap: screen == null
          ? null
          : () {
              final navigator = Navigator.of(context);
              navigator.pop(); // cierra el menú
              navigator.push(MaterialPageRoute(builder: (_) => screen));
            },
    );
  }
}
