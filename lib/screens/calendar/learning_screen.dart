import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/learning_providers.dart';
import '../../providers/repository_providers.dart';
import '../../utils/formatters.dart';
import '../../utils/markdown_utils.dart';
import '../../widgets/markdown/markdown_editing_controller.dart';
import '../../widgets/markdown/markdown_toolbar.dart';

/// Abre "Lo que aprendí" de un día (por defecto, hoy).
void openLearningScreen(BuildContext context, {DateTime? day}) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => LearningScreen(day: dateOnly(day ?? DateTime.now())),
  ));
}

/// "¿Qué aprendí hoy en la Palabra?": un texto corto por día, con el mismo
/// formato que las notas. Se guarda solo.
class LearningScreen extends ConsumerStatefulWidget {
  const LearningScreen({super.key, required this.day});

  /// Día a medianoche.
  final DateTime day;

  @override
  ConsumerState<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends ConsumerState<LearningScreen> {
  final _content = MarkdownEditingController();
  final _focus = FocusNode();
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  String _saved = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _content.addListener(_schedule);
    _lifecycle = AppLifecycleListener(onHide: _flush, onPause: _flush);
    _load();
  }

  Future<void> _load() async {
    final learning =
        await ref.read(learningRepositoryProvider).getDay(widget.day);
    if (!mounted) return;
    _saved = learning?.content ?? '';
    _content.text = _saved;
    setState(() => _loading = false);
    if (_saved.isEmpty) _focus.requestFocus();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    _content.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// RENDIMIENTO: guarda 800 ms después de la última tecla, no en cada letra.
  void _schedule() {
    if (_loading) return;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 800), _save);
  }

  void _flush() {
    _timer?.cancel();
    _save();
  }

  Future<void> _save() async {
    final text = _content.text.trimRight();
    if (_loading || text == _saved) return;
    _saved = text;
    await ref.read(learningRepositoryProvider).save(widget.day, text);
  }

  Future<void> _clear() async {
    _content.text = '';
    await _save();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final isToday = widget.day == dateOnly(DateTime.now());
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => _flush(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lo que aprendí'),
          actions: [
            ListenableBuilder(
              listenable: _content,
              builder: (context, _) => _content.text.trim().isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Borrar',
                      onPressed: _clear,
                    ),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      children: [
                        Text(
                          isToday
                              ? 'Hoy · ${formatDate(widget.day)}'
                              : formatDate(widget.day),
                          style: theme.textTheme.labelLarge
                              ?.copyWith(color: theme.colorScheme.primary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isToday
                              ? '¿Qué te enseñó Dios hoy en su Palabra?'
                              : '¿Qué te enseñó Dios este día en su Palabra?',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Un resumen corto de tu devocional: una verdad, una '
                          'promesa o algo para poner en práctica.',
                          style: theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _content,
                          focusNode: _focus,
                          keyboardType: TextInputType.multiline,
                          maxLines: null,
                          minLines: 8,
                          textCapitalization: TextCapitalization.sentences,
                          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                          strutStyle: StrutStyle(
                            fontSize: theme.textTheme.bodyLarge?.fontSize,
                            height: 1.5,
                            forceStrutHeight: true,
                          ),
                          decoration: const InputDecoration.collapsed(
                              hintText: 'Hoy aprendí que…'),
                        ),
                      ],
                    ),
                  ),
                  ListenableBuilder(
                    listenable: _focus,
                    builder: (context, _) => _focus.hasFocus
                        ? MarkdownToolbar(controller: _content)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Tarjeta de "Lo que aprendí" de un día: muestra el texto o invita a
/// escribirlo. La usan el calendario y la pantalla de Inicio.
class LearningCard extends ConsumerWidget {
  const LearningCard({super.key, required this.day});

  /// Día a medianoche.
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final learning = switch (ref.watch(dayLearningProvider(day))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final isToday = day == dateOnly(DateTime.now());
    final text = learning == null ? '' : markdownToPlainText(learning.content);
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openLearningScreen(context, day: day),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline, color: learningColor),
              const SizedBox(width: 12),
              Expanded(
                child: text.isEmpty
                    ? Text(
                        isToday
                            ? '¿Qué aprendiste hoy en la Palabra?'
                            : '¿Qué aprendiste este día?',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      )
                    : Text(
                        text,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                      ),
              ),
              Icon(text.isEmpty ? Icons.edit_outlined : Icons.chevron_right,
                  size: 20, color: scheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

/// Color de "Lo que aprendí" en el calendario.
const learningColor = Color(0xFFD4A33B);
