import 'package:flutter/material.dart';

import '../../data/database/app_database.dart';

/// Un versículo en el lector: número, texto e indicador de notas.
///
/// Cada versículo es un bloque tocable (y no un párrafo continuo): así el
/// área para tocar es cómoda y, en la etapa 4, el resaltado se pinta
/// como fondo del bloque completo.
class VerseTile extends StatelessWidget {
  const VerseTile({
    super.key,
    required this.verse,
    required this.hasNotes,
    required this.selected,
    required this.onTap,
    this.onLongPress,
    required this.textStyle,
    required this.numberStyle,
    this.highlight,
    this.onCommentaryTap,
  });

  /// Si no es null, en este versículo empieza un pasaje comentado: se
  /// muestra un ícono discreto que abre el comentario.
  final VoidCallback? onCommentaryTap;

  /// RENDIMIENTO: los estilos se calculan una vez por capítulo (en
  /// ChapterView) y no una vez por cada versículo.
  final TextStyle textStyle;
  final TextStyle numberStyle;

  final Verse verse;
  final bool hasNotes;

  /// true mientras su panel está abierto o al llegar desde un enlace.
  final bool selected;
  final VoidCallback onTap;

  /// Mantener presionado: inicia la selección de varios versículos.
  final VoidCallback? onLongPress;

  /// Color de fondo del resaltado (ya adaptado al tema), o null.
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: _background(scheme),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
        child: Text.rich(
          TextSpan(
            children: [
              if (onCommentaryTap != null)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: GestureDetector(
                    onTap: onCommentaryTap,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.auto_stories_outlined,
                        size: (textStyle.fontSize ?? 18) * 0.8,
                        color: scheme.outline,
                        semanticLabel: 'Ver comentario',
                      ),
                    ),
                  ),
                ),
              TextSpan(text: '${verse.verse}  ', style: numberStyle),
              // Resaltado tipo marcador: solo detrás de las letras.
              TextSpan(
                text: verse.content,
                style: highlight == null
                    ? null
                    : TextStyle(backgroundColor: highlight, height: 1.25),
              ),
              if (hasNotes)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(
                      Icons.edit_note,
                      size: 18,
                      color: scheme.primary,
                      semanticLabel: 'Tiene notas',
                    ),
                  ),
                ),
            ],
          ),
          style: textStyle,
          // Interlineado fijo: el resaltado cubre la altura de las letras,
          // no la línea completa.
          strutStyle: StrutStyle.fromTextStyle(textStyle, forceStrutHeight: true),
        ),
      ),
    );
  }

  /// Fondo del bloque solo cuando su panel está abierto (el resaltado ya
  /// no pinta el bloque: va detrás de las letras).
  Color? _background(ColorScheme scheme) =>
      selected ? scheme.primary.withValues(alpha: 0.12) : null;
}
