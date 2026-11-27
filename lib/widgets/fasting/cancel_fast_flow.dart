import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/repository_providers.dart';
import '../../theme/app_theme.dart';

/// Texto de respaldo por si el capítulo aún no está disponible.
const _fallbackVerse =
    'He peleado la buena batalla, he acabado la carrera, he guardado la fe.';

/// Las tres pantallas antes de interrumpir un ayuno.
/// Devuelve true solo si la persona confirma en las tres.
Future<bool> confirmCancelFast(BuildContext context, WidgetRef ref) async {
  // 1. ¿Estás seguro?
  final first = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.local_fire_department_outlined),
      title: const Text('¿Seguro que quieres interrumpir tu ayuno?'),
      content: const Text('Tu ayuno quedará registrado hasta hoy.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Sí'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('No, seguir ayunando'),
        ),
      ],
    ),
  );
  if (first != true || !context.mounted) return false;

  // 2. Las palabras de Pablo (2 Timoteo 4:7), tomadas de la Biblia de la app.
  var verse = _fallbackVerse;
  try {
    final chapter = await ref.read(bibleRepositoryProvider).getChapter(55, 4);
    verse = chapter.firstWhere((v) => v.verse == 7).content;
  } catch (_) {}
  if (!context.mounted) return false;
  final second = await showDialog<bool>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return AlertDialog(
        title: const Text('Antes de decidir…'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '“$verse”',
              style: ReadingStyle.of(context)
                  .apply(theme.textTheme.bodyLarge!, scale: 1.05)
                  .copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            Text('2 Timoteo 4:7',
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: theme.colorScheme.primary)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Aun así, terminar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Seguiré la carrera'),
          ),
        ],
      );
    },
  );
  if (second != true || !context.mounted) return false;

  // 3. Última pregunta.
  final third = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Estas seguro :( ?', textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Sí, terminar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('No, sigo'),
        ),
      ],
    ),
  );
  return third == true;
}
