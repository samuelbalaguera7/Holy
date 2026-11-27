import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/repository_providers.dart';
import '../../widgets/markdown/markdown_editing_controller.dart';
import '../../widgets/markdown/markdown_toolbar.dart';

/// "¿Qué aprendí en este capítulo?": se abre al terminar un capítulo y se
/// guarda solo mientras escribes.
class ChapterLearningScreen extends ConsumerStatefulWidget {
  const ChapterLearningScreen({super.key, required this.chapterId});

  final int chapterId;

  @override
  ConsumerState<ChapterLearningScreen> createState() =>
      _ChapterLearningScreenState();
}

class _ChapterLearningScreenState extends ConsumerState<ChapterLearningScreen> {
  final _content = MarkdownEditingController();
  final _focus = FocusNode();
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  String _saved = '';
  String _title = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _content.addListener(_schedule);
    _lifecycle = AppLifecycleListener(onHide: _flush, onPause: _flush);
    _load();
  }

  Future<void> _load() async {
    final chapter =
        await ref.read(readingRepositoryProvider).getChapter(widget.chapterId);
    if (!mounted) return;
    _saved = chapter?.learned ?? '';
    _title = chapter?.title ?? '';
    _content.text = _saved;
    setState(() => _loading = false);
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    _content.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// RENDIMIENTO: guarda 800 ms después de la última tecla.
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
    await ref.read(readingRepositoryProvider).saveLearned(widget.chapterId, text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => _flush(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lo que aprendí'),
          actions: [
            TextButton(
              onPressed: () {
                _flush();
                Navigator.of(context).pop();
              },
              child: const Text('Listo'),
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
                        Text(_title,
                            style: theme.textTheme.labelLarge
                                ?.copyWith(color: theme.colorScheme.primary)),
                        const SizedBox(height: 6),
                        Text('¿Qué aprendí en este capítulo?',
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Una idea, una verdad o algo para poner en práctica.',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant),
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
                              hintText: 'En este capítulo aprendí que…'),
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
