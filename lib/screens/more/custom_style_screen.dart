import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/settings_providers.dart';
import '../../theme/app_styles.dart';

/// Colores personalizados: fondo y acento con una paleta completa de tonos,
/// más el difuminado del fondo.
///
/// RENDIMIENTO: mientras eliges, solo cambia esta pantalla (la vista
/// previa). La app completa cambia una sola vez, al tocar "Aplicar".
class CustomStyleScreen extends ConsumerStatefulWidget {
  const CustomStyleScreen({super.key});

  @override
  ConsumerState<CustomStyleScreen> createState() => _CustomStyleScreenState();
}

class _CustomStyleScreenState extends ConsumerState<CustomStyleScreen> {
  late HSVColor _background;
  late HSVColor _accent;
  late double _blur;
  bool _editingAccent = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(appearanceProvider);
    _background = HSVColor.fromColor(Color(s.customBackground));
    _accent = HSVColor.fromColor(Color(s.customAccent));
    _blur = s.customBlur;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = AppStyles.custom(
      background: _background.toColor(),
      accent: _accent.toColor(),
      blur: _blur,
    );
    final current = _editingAccent ? _accent : _background;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Colores personalizados'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(appearanceProvider.notifier).setCustomStyle(
                    background: _background.toColor(),
                    accent: _accent.toColor(),
                    blur: _blur,
                  );
              Navigator.pop(context);
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
      // Sin desplazamiento: así arrastrar dentro de la paleta no mueve la
      // pantalla. La vista previa ocupa el espacio que sobre.
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _Preview(style: style)),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                      value: false,
                      icon: Icon(Icons.format_color_fill),
                      label: Text('Fondo')),
                  ButtonSegment(
                      value: true,
                      icon: Icon(Icons.palette_outlined),
                      label: Text('Acento')),
                ],
                selected: {_editingAccent},
                onSelectionChanged: (s) => setState(() => _editingAccent = s.first),
              ),
              const SizedBox(height: 16),
              _HsvPicker(
                color: current,
                onChanged: (c) => setState(() {
                  if (_editingAccent) {
                    _accent = c;
                  } else {
                    _background = c;
                  }
                }),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Difuminado', style: theme.textTheme.bodyLarge),
                  Expanded(
                    child: Slider(
                      value: _blur,
                      onChanged: (v) => setState(() => _blur = v),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text('${(_blur * 100).round()}%',
                        textAlign: TextAlign.end),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Vista previa: fondo con difuminado, una tarjeta y un botón con el acento.
class _Preview extends StatelessWidget {
  const _Preview({required this.style});

  final AppStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: RadialGradient(
          center: const Alignment(0, -0.3),
          radius: 1.2,
          colors: [style.backgroundCenter, style.backgroundEdge],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Juan 3:16',
              style: TextStyle(
                  color: style.accent, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            'Porque de tal manera amó Dios al mundo…',
            style: TextStyle(color: style.text, fontSize: 17, height: 1.5),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: style.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_note, color: style.accent),
                const SizedBox(width: 8),
                Text('Mis anotaciones', style: TextStyle(color: style.text)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Selector de color completo: un recuadro de saturación y brillo, y una
/// barra con todos los tonos.
class _HsvPicker extends StatelessWidget {
  const _HsvPicker({required this.color, required this.onChanged});

  final HSVColor color;
  final ValueChanged<HSVColor> onChanged;

  static const _height = 150.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;

      void updateSquare(Offset p) => onChanged(color
          .withSaturation((p.dx / width).clamp(0.0, 1.0))
          .withValue(1 - (p.dy / _height).clamp(0.0, 1.0)));
      void updateHue(Offset p) =>
          onChanged(color.withHue((p.dx / width).clamp(0.0, 1.0) * 359.9));

      return Column(
        children: [
          GestureDetector(
            onPanDown: (d) => updateSquare(d.localPosition),
            onPanUpdate: (d) => updateSquare(d.localPosition),
            child: SizedBox(
              width: width,
              height: _height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(colors: [
                          Colors.white,
                          HSVColor.fromAHSV(1, color.hue, 1, 1).toColor(),
                        ]),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: color.saturation * width - 11,
                    top: (1 - color.value) * _height - 11,
                    child: _Thumb(color: color.toColor()),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onPanDown: (d) => updateHue(d.localPosition),
            onPanUpdate: (d) => updateHue(d.localPosition),
            child: SizedBox(
              width: width,
              height: 28,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Positioned.fill(
                    top: 4,
                    bottom: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(colors: [
                          for (var h = 0; h <= 360; h += 60)
                            HSVColor.fromAHSV(1, h % 360, 1, 1).toColor(),
                        ]),
                      ),
                    ),
                  ),
                  Positioned(
                    left: color.hue / 360 * width - 11,
                    child: _Thumb(
                        color: HSVColor.fromAHSV(1, color.hue, 1, 1).toColor()),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
      );
}
