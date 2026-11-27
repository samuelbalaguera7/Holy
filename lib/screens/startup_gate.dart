import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/database_providers.dart';

/// Muestra un indicador de carga mientras se importa el contenido fijo
/// y, al terminar, muestra [child] (la app real).
class StartupGate extends ConsumerWidget {
  const StartupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(contentImportProvider);
    return status.when(
      data: (_) => child,
      loading: () => const _LoadingView(),
      error: (error, _) => _ErrorView(
        error: error,
        onRetry: () => ref.invalidate(contentImportProvider),
      ),
    );
  }
}

/// Bienvenida: el logo "respira" suavemente mientras se prepara la Biblia.
///
/// RENDIMIENTO: solo anima escala y opacidad (transformaciones que la GPU
/// aplica sin volver a dibujar la imagen), y se detiene al salir.
class _LoadingView extends StatefulWidget {
  const _LoadingView();

  @override
  State<_LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<_LoadingView>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  late final _curve =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Resplandor fijo detrás del logo (no se anima: no cuesta nada).
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.35),
                    blurRadius: 60,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: ScaleTransition(
                scale: Tween(begin: 0.94, end: 1.0).animate(_curve),
                child: FadeTransition(
                  opacity: Tween(begin: 0.75, end: 1.0).animate(_curve),
                  child: Image.asset('assets/data/holy_logo.png',
                      width: 112, height: 112),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text('Holy', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Preparando la Biblia…',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              const Text('No se pudo preparar el contenido.'),
              const SizedBox(height: 8),
              Text('$error', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
            ],
          ),
        ),
      ),
    );
  }
}
