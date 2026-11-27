import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/settings_providers.dart';
import '../../screens/more/custom_style_screen.dart';
import '../../theme/app_fonts.dart';
import '../../theme/app_styles.dart';
import '../../theme/app_theme.dart';

/// Ajustes de apariencia: estilo de color, tipografías y lectura.
class AppearanceSection extends ConsumerStatefulWidget {
  const AppearanceSection({super.key});

  @override
  ConsumerState<AppearanceSection> createState() => _AppearanceSectionState();
}

class _AppearanceSectionState extends ConsumerState<AppearanceSection> {
  // RENDIMIENTO: mientras se arrastran los deslizadores solo cambia esta
  // vista previa; el tema de toda la app se actualiza al soltar.
  double? _fontSize;
  double? _lineHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(appearanceProvider);
    final notifier = ref.read(appearanceProvider.notifier);
    final fontSize = _fontSize ?? settings.fontSize;
    final lineHeight = _lineHeight ?? settings.lineHeight;
    final previewStyle = ReadingStyle(
      fontFamily: AppFonts.familyOf(settings.readingFont),
      fontSize: fontSize,
      lineHeight: lineHeight,
    ).apply(theme.textTheme.bodyLarge!);

    void commitReading() {
      notifier.setReading(fontSize: fontSize, lineHeight: lineHeight);
      setState(() {
        _fontSize = null;
        _lineHeight = null;
      });
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Title('Estilo', theme),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StyleCard(
                label: 'Automático',
                styles: const [AppStyles.crema, AppStyles.holy],
                selected: settings.styleId == AppStyles.auto,
                onTap: () => notifier.setStyle(AppStyles.auto),
              ),
              for (final style in AppStyles.all)
                _StyleCard(
                  label: style.name,
                  styles: [style],
                  selected: settings.styleId == style.id,
                  onTap: () => notifier.setStyle(style.id),
                ),
              // Personalizado: abre el selector de color.
              _StyleCard(
                label: 'Personalizado',
                styles: [settings.customStyle],
                selected: settings.styleId == AppStyles.customId,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const CustomStyleScreen())),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Automático usa Crema de día y Holy de noche, según el teléfono.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          _Title('Tipografía de la app', theme),
          _FontChips(
            options: AppFonts.ui,
            selected: settings.uiFont,
            onSelected: notifier.setUiFont,
          ),
          const SizedBox(height: 20),
          _Title('Lectura', theme),
          _FontChips(
            options: AppFonts.reading,
            selected: settings.readingFont,
            onSelected: notifier.setReadingFont,
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: 'Tamaño',
            value: fontSize,
            min: 14,
            max: 28,
            divisions: 14,
            display: fontSize.round().toString(),
            onChanged: (v) => setState(() => _fontSize = v),
            onChangeEnd: (_) => commitReading(),
          ),
          _SliderRow(
            label: 'Interlineado',
            value: lineHeight,
            min: 1.2,
            max: 2.2,
            divisions: 10,
            display: lineHeight.toStringAsFixed(1),
            onChanged: (v) => setState(() => _lineHeight = v),
            onChangeEnd: (_) => commitReading(),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Modo enfoque'),
            subtitle: const Text('Oculta las barras al desplazarte en la lectura'),
            value: settings.focusMode,
            onChanged: notifier.setFocusMode,
          ),
          Card.filled(
            margin: const EdgeInsets.only(top: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Porque de tal manera amó Dios al mundo, que ha dado á su '
                'Hijo unigénito, para que todo aquel que en él cree, no se '
                'pierda, mas tenga vida eterna.',
                style: previewStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, this.theme);

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: theme.textTheme.labelLarge
                ?.copyWith(color: theme.colorScheme.primary)),
      );
}

/// Muestra de un estilo: su degradado y su color de acento.
class _StyleCard extends StatelessWidget {
  const _StyleCard({
    required this.label,
    required this.styles,
    required this.selected,
    required this.onTap,
  });

  final String label;

  /// Uno o dos estilos (Automático muestra Crema y Holy partidos).
  final List<AppStyle> styles;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Estilo $label',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 92,
          child: Column(
            children: [
              Container(
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                    width: selected ? 2.5 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    for (final style in styles)
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              radius: 1.1,
                              colors: [style.backgroundCenter, style.backgroundEdge],
                            ),
                          ),
                          child: Center(
                            child: CircleAvatar(
                                radius: 9, backgroundColor: style.accent),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(label,
                  style: Theme.of(context).textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

class _FontChips extends StatelessWidget {
  const _FontChips({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<FontOption> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final option in options)
            ChoiceChip(
              label: Text(option.label),
              selected: option.id == selected,
              onSelected: (_) => onSelected(option.id),
            ),
        ],
      );
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.display,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String display;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          SizedBox(width: 92, child: Text(label)),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
          SizedBox(width: 32, child: Text(display, textAlign: TextAlign.end)),
        ],
      );
}
