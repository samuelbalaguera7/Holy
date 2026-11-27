import 'dart:async';

import 'package:flutter/material.dart';

import '../../utils/formatters.dart';

/// Momento visual al marcar una oración como respondida.
/// Se cierra solo a los 3 segundos o al tocar fuera.
Future<void> showAnsweredCelebration(BuildContext context, {required int days}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) =>
        _Celebration(days: days),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

class _Celebration extends StatefulWidget {
  const _Celebration({required this.days});

  final int days;

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final message = widget.days == 0
        ? 'Dios respondió hoy'
        : 'Dios respondió después de ${daysLabel(widget.days)}';
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // RENDIMIENTO: una sola animación de escala (transformación de
            // GPU) que se ejecuta una vez.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.6),
                      blurRadius: 50,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: Icon(Icons.check_rounded, size: 72, color: scheme.onPrimary),
              ),
            ),
            const SizedBox(height: 32),
            Text(message,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(color: Colors.white)),
            const SizedBox(height: 8),
            Text('¡Gloria a Dios!',
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
