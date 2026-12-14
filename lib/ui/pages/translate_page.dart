import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/config.dart';
import '../../core/tokens.dart';
import '../../models/dialect.dart';
import '../../models/translation.dart';
import '../../services/translator.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';
import 'home_shell.dart';

class TranslatePage extends StatefulWidget {
  const TranslatePage({
    super.key,
    required this.state,
    required this.onNavigate,
  });

  final AppState state;
  final ValueChanged<int> onNavigate;

  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    _controller.text = text;
    _controller.selection =
        TextSelection.collapsed(offset: _controller.text.length);
    setState(() {});
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    showToast(context, 'اتنقلت للكليب بورد');
  }

  void _translate() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      _focus.requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();
    widget.state.translate(text, widget.state.dialect);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final count = _controller.text.trim().length;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: pagePadding,
            children: [
              const SizedBox(height: Space.x2),
              Row(
                children: [
                  const BrandMark(size: 42),
                  const SizedBox(width: Space.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('لهجة', style: textTheme.headlineSmall),
                        const SizedBox(height: 1),
                        Text(
                          'من المصري للدارجة',
                          style: textTheme.bodySmall?.copyWith(
                            color: c.inkFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => widget.onNavigate(2),
                    child: Tag(
                      label: state.readyProviders.isEmpty
                          ? 'حط مفتاح'
                          : state.readyProviders.first.label,
                      icon: state.readyProviders.isEmpty
                          ? LucideIcons.keyRound
                          : LucideIcons.sparkles,
                      background: state.readyProviders.isEmpty
                          ? c.dangerSoft
                          : c.surfaceAlt,
                      color: state.readyProviders.isEmpty ? c.danger : c.inkSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.x5),
              _DialectCard(state: state),
              const SizedBox(height: Space.x3),
              GlassPanel(
                padding: const EdgeInsets.fromLTRB(
                  Space.x4,
                  Space.x3,
                  Space.x4,
                  Space.x2,
                ),
                tint: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF221C17)
                    : const Color(0xFFFFFEFA),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: c.inkFaint,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: Space.x2),
                        Text('بالمصري', style: textTheme.titleSmall),
                        const Spacer(),
                        Text(
                          '$count/${AppConfig.maxInputChars}',
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.x1),
                    TextField(
                      controller: _controller,
                      focusNode: _focus,
                      maxLines: null,
                      minLines: 3,
                      maxLength: AppConfig.maxInputChars,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      style: textTheme.bodyLarge,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: Space.x2,
                        ),
                        counterText: '',
                        hintText: 'اكتب جملة أو كلام بالمصري وهنترجمه للدارجة…',
                      ),
                    ),
                    Row(
                      children: [
                        IconSquare(
                          icon: LucideIcons.clipboardPaste,
                          tooltip: 'لصق',
                          onTap: _paste,
                          size: 36,
                          iconSize: 17,
                          background: Colors.transparent,
                        ),
                        if (_controller.text.isNotEmpty)
                          IconSquare(
                            icon: LucideIcons.x,
                            tooltip: 'مسح',
                            onTap: () {
                              _controller.clear();
                              state.clearResult();
                              setState(() {});
                            },
                            size: 36,
                            iconSize: 17,
                            background: Colors.transparent,
                          ),
                        const Spacer(),
                        Text(
                          state.dialect.full,
                          style: textTheme.labelSmall,
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          LucideIcons.arrowLeft,
                          size: 13,
                          color: c.inkFaint,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.x3),
              PrimaryButton(
                label: 'ترجم للدارجة ${state.dialect.nameInSentence}',
                icon: LucideIcons.sparkles,
                loading: state.translating,
                onPressed: count == 0 ? null : _translate,
              ),
              const SizedBox(height: Space.x5),
              if (state.notice != null) ...[
                _Notice(text: state.notice!),
                const SizedBox(height: Space.x3),
              ],
              _resultArea(state),
              barSpacer,
            ],
          ),
        );
      },
    );
  }

  Widget _resultArea(AppState state) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: _resultChild(state),
    );
  }

  Widget _resultChild(AppState state) {
    if (state.translating) {
      return const _ResultSkeleton(key: ValueKey('skeleton'));
    }
    final error = state.error;
    if (error != null) {
      return _ErrorCard(
        key: ValueKey(error.message),
        error: error,
        onRetry: state.retry,
      );
    }
    final result = state.result;
    if (result != null) {
      return _ResultCard(
        key: ValueKey(result.id),
        entry: result,
        fromCache: state.resultFromCache,
        onCopy: () => _copy(result.output),
        onRefresh: state.retry,
        onReuse: () {
          _controller.text = result.source;
          setState(() {});
        },
      );
    }
    return _EmptyResult(
      key: const ValueKey('empty'),
      onPick: (sample) {
        _controller.text = sample;
        setState(() {});
        _focus.requestFocus();
      },
    );
  }
}

class _DialectCard extends StatelessWidget {
  const _DialectCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GlassPanel(
      padding: const EdgeInsets.all(Space.x3),
      blur: 14,
      child: Row(
        children: [
          Expanded(
            child: Segmented<Dialect>(
              values: Dialect.values,
              labelOf: (d) => d.short,
              selected: state.dialect,
              onChanged: (d) => state.setDialect(d),
              onGlass: true,
            ),
          ),
          const SizedBox(width: Space.x2),
          IconSquare(
            icon: LucideIcons.arrowLeftRight,
            tooltip: 'بدّل اللهجة',
            onTap: () => state.setDialect(state.dialect.other),
            color: c.primary,
            background: c.primarySoft,
          ),
        ],
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.color,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'PlexArabic',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    super.key,
    required this.entry,
    required this.fromCache,
    required this.onCopy,
    required this.onRefresh,
    required this.onReuse,
  });

  final TranslationEntry entry;
  final bool fromCache;
  final VoidCallback onCopy;
  final VoidCallback onRefresh;
  final VoidCallback onReuse;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(
        Space.x4,
        Space.x3,
        Space.x4,
        Space.x3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Tag(label: entry.dialect.full),
              if (fromCache) ...[
                const SizedBox(width: Space.x2),
                Tag(
                  label: 'من الذاكرة',
                  icon: LucideIcons.database,
                  background: c.surfaceAlt,
                  color: c.inkSoft,
                ),
              ],
              const Spacer(),
              IconSquare(
                icon: LucideIcons.copy,
                tooltip: 'نسخ الترجمة',
                onTap: onCopy,
                size: 36,
                iconSize: 16,
                background: c.surfaceAlt,
              ),
            ],
          ),
          const SizedBox(height: Space.x3),
          SelectableText(
            entry.output,
            style: textTheme.bodyLarge,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: Space.x3),
          Divider(color: c.line, height: 1),
          const SizedBox(height: Space.x2),
          Row(
            children: [
              Icon(LucideIcons.penLine, size: 13, color: c.inkFaint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  entry.source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: c.inkFaint),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.x1),
          Row(
            children: [
              _TextAction(
                label: 'ترجم تاني',
                icon: LucideIcons.refreshCw,
                onTap: onRefresh,
                color: c.primary,
              ),
              const SizedBox(width: Space.x4),
              _TextAction(
                label: 'عدّل النص',
                icon: LucideIcons.penLine,
                onTap: onReuse,
                color: c.inkSoft,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({super.key, required this.error, required this.onRetry});

  final TranslateException error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Space.x4),
      decoration: BoxDecoration(
        color: c.dangerSoft,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: c.danger.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.circleAlert, size: 18, color: c.danger),
              const SizedBox(width: Space.x2),
              Text(
                _title(error.kind),
                style: textTheme.titleSmall?.copyWith(color: c.danger),
              ),
            ],
          ),
          const SizedBox(height: Space.x2),
          Text(
            error.message,
            style: textTheme.bodyMedium?.copyWith(height: 1.7),
          ),
          if (error.retryable) ...[
            const SizedBox(height: Space.x3),
            QuietButton(
              label: 'حاول تاني',
              icon: LucideIcons.refreshCw,
              onPressed: () => onRetry(),
            ),
          ],
        ],
      ),
    );
  }

  String _title(TranslateErrorKind kind) {
    switch (kind) {
      case TranslateErrorKind.rateLimited:
        return 'المحرك مشغول';
      case TranslateErrorKind.unauthorized:
        return 'المفتاح مشكلة';
      case TranslateErrorKind.modelMissing:
        return 'الموديل مش موجود';
      case TranslateErrorKind.network:
        return 'مفيش اتصال';
      case TranslateErrorKind.timeout:
        return 'الرد اتأخر';
      case TranslateErrorKind.server:
        return 'خطأ من السيرفر';
      case TranslateErrorKind.badResponse:
        return 'رد غير مفهوم';
      case TranslateErrorKind.emptyInput:
        return 'مفيش نص';
    }
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x3,
        vertical: Space.x2 + 2,
      ),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.info, size: 15, color: c.inkSoft),
          const SizedBox(width: Space.x2),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  static const List<String> _samples = [
    'عامل ايه يا صاحبي، وحشتني',
    'ممكن تجيبلي كوباية شاي من غير سكر',
    'انا هتأخر عليك نص ساعة، سامحني',
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        const EmptyArt(size: 84),
        const SizedBox(height: Space.x3),
        Text('الترجمة هتظهر هنا', style: textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'اكتب بالمصري واختار الدارجة، والباقي علينا.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: c.inkFaint),
        ),
        const SizedBox(height: Space.x4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.x2,
          runSpacing: Space.x2,
          children: [
            for (final sample in _samples)
              GestureDetector(
                onTap: () => onPick(sample),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.x3,
                    vertical: Space.x2,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(Radii.pill),
                    border: Border.all(color: c.line),
                  ),
                  child: Text(
                    sample,
                    style: textTheme.labelMedium?.copyWith(color: c.inkSoft),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ResultSkeleton extends StatelessWidget {
  const _ResultSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    Widget bar(double widthFactor) => FractionallySizedBox(
          widthFactor: widthFactor,
          alignment: Alignment.centerRight,
          child: Container(
            height: 12,
            margin: const EdgeInsets.only(bottom: Space.x2),
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
          ),
        );
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 74,
                height: 20,
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(Radii.pill),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: c.primary),
              ),
            ],
          ),
          const SizedBox(height: Space.x3),
          bar(1),
          bar(0.86),
          bar(0.55),
        ],
      ),
    );
  }
}
