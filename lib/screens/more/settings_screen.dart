import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/backup_providers.dart';
import '../../providers/settings_providers.dart';
import '../../services/backup/backup_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/settings/appearance_section.dart';

/// Ajustes: apariencia, respaldo (etapa 8) e información de la app.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final lastBackup = ref.watch(lastBackupProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const AppearanceSection(),
          const Divider(),
          const _SectionTitle('Copia de seguridad'),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Exportar respaldo'),
            subtitle: Text(lastBackup == null
                ? 'Aún no has exportado ningún respaldo'
                : 'Último respaldo: ${formatDateTime(lastBackup)}'),
            onTap: () => _export(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Importar respaldo'),
            subtitle: const Text('Reemplaza los datos actuales'),
            onTap: () => _import(context, ref),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Incluye notas, secciones, resaltados, favoritos y oraciones. '
              'La Biblia y el diccionario ya vienen en la app.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const Divider(),
          const _SectionTitle('Acerca de'),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('Texto bíblico'),
            subtitle: Text(
              'Reina-Valera 1909 (dominio público)',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _export(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final service = ref.read(backupServiceProvider);
    final content = await service.exportJson();
    final saved = await ref
        .read(backupDestinationProvider)
        .save(fileName: service.fileName(), content: content);
    if (saved) {
      ref.read(lastBackupProvider.notifier).markNow();
      messenger.showSnackBar(const SnackBar(content: Text('Respaldo exportado')));
    }
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('No se pudo exportar: $e')));
  }
}

Future<void> _import(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final service = ref.read(backupServiceProvider);
  try {
    final content = await ref.read(backupDestinationProvider).load();
    if (content == null) return; // canceló

    final backup = service.parse(content);
    if (!context.mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Restaurar respaldo',
      message: 'Respaldo del ${formatDateTime(backup.exportedAt)}:\n'
          '• ${notesCountLabel(backup.count('notes'))}\n'
          '• ${backup.count('prayer_requests')} peticiones de oración\n'
          '• ${backup.count('highlights')} resaltados y '
          '${backup.count('favorites')} favoritos\n'
          '• ${backup.count('reading_books')} libros\n\n'
          'Reemplazará TODOS tus datos actuales y no se puede deshacer. '
          'Si quieres conservarlos, exporta primero un respaldo.',
      confirmLabel: 'Restaurar',
      destructive: true,
    );
    if (!confirmed) return;

    await service.restore(backup);
    messenger.showSnackBar(const SnackBar(content: Text('Respaldo restaurado')));
  } on UnsupportedError catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message ?? 'No disponible en esta versión')));
  } on BackupFormatException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('No se pudo restaurar: $e')));
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(text,
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.primary)),
    );
  }
}
