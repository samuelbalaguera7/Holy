import 'package:flutter/material.dart';

import '../models/bible_reference.dart';
import 'markdown/markdown_editing_controller.dart';
import 'markdown/markdown_toolbar.dart';
import 'notes/reference_chips.dart';

/// Editor de un documento con título, referencias y texto con formato.
/// Lo usan las notas y las peticiones de oración.
///
/// La barra de formato aparece solo mientras el texto tiene el foco.
class DocumentEditor extends StatelessWidget {
  const DocumentEditor({
    super.key,
    required this.title,
    this.author,
    required this.content,
    required this.contentFocus,
    required this.references,
    required this.onReferencesChanged,
    required this.defaultBookId,
    this.autofocusTitle = false,
    this.showTitle = true,
    this.extra,
    this.contentHint = 'Escribe aquí…',
  });

  final TextEditingController title;

  /// Autor del mensaje (null = no se muestra el campo).
  final TextEditingController? author;
  final MarkdownEditingController content;
  final FocusNode contentFocus;
  final List<BibleReference> references;
  final ValueChanged<List<BibleReference>> onReferencesChanged;
  final int defaultBookId;
  final bool autofocusTitle;

  /// false en notas de versículos: el título son las referencias.
  final bool showTitle;

  /// Contenido adicional bajo las referencias (ej. fecha de registro).
  final Widget? extra;
  final String contentHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (showTitle) ...[
              TextField(
                  controller: title,
                  autofocus: autofocusTitle,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => contentFocus.requestFocus(),
                  style: theme.textTheme.headlineSmall,
                  decoration: const InputDecoration.collapsed(hintText: 'Título'),
                ),
                if (author != null) ...[
                  const SizedBox(height: 6),
                  TextField(
                    controller: author,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => contentFocus.requestFocus(),
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: theme.colorScheme.primary),
                    decoration: const InputDecoration.collapsed(
                        hintText: 'Autor (opcional)'),
                  ),
                ],
                const SizedBox(height: 12),
              ],
              ReferencesEditor(
                references: references,
                defaultBookId: defaultBookId,
                onChanged: onReferencesChanged,
              ),
              if (extra != null) ...[const SizedBox(height: 8), extra!],
              const SizedBox(height: 16),
              TextField(
                controller: content,
                focusNode: contentFocus,
                autofocus: autofocusTitle && !showTitle,
                keyboardType: TextInputType.multiline,
                maxLines: null,
                minLines: 12,
                textCapitalization: TextCapitalization.sentences,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                // Interlineado fijo para que el resaltado parezca un marcador.
                strutStyle: StrutStyle(
                  fontSize: theme.textTheme.bodyLarge?.fontSize,
                  height: 1.5,
                  forceStrutHeight: true,
                ),
                decoration: InputDecoration.collapsed(hintText: contentHint),
              ),
            ],
          ),
        ),
        // Solo esta parte se reconstruye cuando cambia el foco.
        ListenableBuilder(
          listenable: contentFocus,
          builder: (context, _) => contentFocus.hasFocus
              ? MarkdownToolbar(controller: content)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
