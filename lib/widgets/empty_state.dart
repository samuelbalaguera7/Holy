import 'package:flutter/material.dart';

/// Estado vacío con una ilustración sencilla: un resplandor suave, un
/// ícono y pequeños destellos.
///
/// RENDIMIENTO: está hecho con formas e íconos (sin imágenes), así que no
/// agrega peso a la app y se dibuja al instante.
class EmptyState extends StatelessWidget {
  const EmptyState(this.message,
      {super.key, this.icon = Icons.auto_awesome_outlined});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        scheme.primary.withValues(alpha: 0.22),
                        scheme.primary.withValues(alpha: 0),
                      ]),
                    ),
                    child: const SizedBox.expand(),
                  ),
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.primaryContainer,
                    ),
                    child: Icon(icon, size: 40, color: scheme.primary),
                  ),
                  Positioned(
                    top: 18,
                    right: 22,
                    child: Icon(Icons.auto_awesome,
                        size: 16, color: scheme.primary.withValues(alpha: 0.7)),
                  ),
                  Positioned(
                    bottom: 24,
                    left: 20,
                    child: Icon(Icons.auto_awesome,
                        size: 11, color: scheme.primary.withValues(alpha: 0.5)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
