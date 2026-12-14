import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/config.dart';
import '../../core/providers.dart';
import '../../core/tokens.dart';
import '../../models/dialect.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.state, this.embedded = false});

  final AppState state;
  final bool embedded;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Map<String, TextEditingController> _keys = {};
  late final Map<String, TextEditingController> _bases = {};
  late final Map<String, TextEditingController> _models = {};
  final Map<String, bool> _reveal = {};
  final Map<String, String?> _testMessage = {};
  String? _open;

  @override
  void initState() {
    super.initState();
    for (final p in widget.state.providers) {
      _keys[p.id] = TextEditingController(text: p.key);
      _bases[p.id] = TextEditingController(text: p.baseUrl);
      _models[p.id] = TextEditingController(text: p.model);
    }
    _open = widget.state.providers.first.id;
  }

  @override
  void dispose() {
    for (final c in _keys.values) {
      c.dispose();
    }
    for (final c in _bases.values) {
      c.dispose();
    }
    for (final c in _models.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _test(AppState state, String id) async {
    setState(() => _testMessage[id] = '...');
    final message = await state.testProvider(id);
    if (!mounted) return;
    setState(() => _testMessage[id] = message ?? 'شغّال ✓');
  }

  Future<void> _confirmClear(AppState state) async {
    final c = AppColors.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('مسح كل السجل؟'),
        content: const Text('كل الترجمات المحفوظة هتتمسح من الجهاز.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء', style: TextStyle(color: c.inkSoft)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('امسح', style: TextStyle(color: c.danger)),
          ),
        ],
      ),
    );
    if (ok == true) await state.clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final state = widget.state;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: pagePadding,
            children: [
              const SizedBox(height: Space.x2),
              if (!widget.embedded)
                PageHeader(
                  title: 'الإعدادات',
                  leading: IconSquare(
                    icon: LucideIcons.arrowRight,
                    tooltip: 'رجوع',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                )
              else
                const PageHeader(
                  title: 'الإعدادات',
                  subtitle: 'المفاتيح والمزوّدين والمظهر',
                ),
              const SizedBox(height: Space.x5),
              const SectionLabel('مزوّدو الترجمة'),
              Text(
                'التطبيق بيجرب المزوّدين بالترتيب. لو واحد خلصت حصته، بيكمّل على اللي بعده لوحده.',
                style: textTheme.bodySmall?.copyWith(color: c.inkFaint),
              ),
              const SizedBox(height: Space.x3),
              for (final provider in state.providers) ...[
                _ProviderCard(
                  provider: provider,
                  open: _open == provider.id,
                  onToggleOpen: () => setState(
                    () => _open = _open == provider.id ? null : provider.id,
                  ),
                  keyController: _keys[provider.id]!,
                  baseController: _bases[provider.id]!,
                  modelController: _models[provider.id]!,
                  reveal: _reveal[provider.id] ?? false,
                  onReveal: () => setState(
                    () => _reveal[provider.id] = !(_reveal[provider.id] ?? false),
                  ),
                  testMessage: _testMessage[provider.id],
                  onTest: () => _test(state, provider.id),
                  onKeyChanged: (v) => state.updateProvider(provider.id, key: v),
                  onBaseChanged: (v) =>
                      state.updateProvider(provider.id, baseUrl: v),
                  onModelChanged: (v) =>
                      state.updateProvider(provider.id, model: v),
                  onEnabled: (v) =>
                      state.updateProvider(provider.id, enabled: v),
                ),
                const SizedBox(height: Space.x2),
              ],
              const SizedBox(height: Space.x4),
              const SectionLabel('المظهر'),
              SurfaceCard(
                child: Segmented<ThemeMode>(
                  values: const [
                    ThemeMode.system,
                    ThemeMode.light,
                    ThemeMode.dark,
                  ],
                  labelOf: (m) => switch (m) {
                    ThemeMode.system => 'زي النظام',
                    ThemeMode.light => 'فاتح',
                    ThemeMode.dark => 'غامق',
                  },
                  selected: state.themeMode,
                  onChanged: (m) => state.setThemeMode(m),
                ),
              ),
              const SizedBox(height: Space.x4),
              const SectionLabel('اللهجة الافتراضية'),
              SurfaceCard(
                child: Segmented<Dialect>(
                  values: Dialect.values,
                  labelOf: (d) => d.short,
                  selected: state.dialect,
                  onChanged: (d) => state.setDialect(d),
                ),
              ),
              const SizedBox(height: Space.x4),
              const SectionLabel('البيانات'),
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.x4,
                  vertical: Space.x3,
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.database, size: 18, color: c.inkSoft),
                    const SizedBox(width: Space.x3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('السجل المحفوظ', style: textTheme.titleSmall),
                          Text(
                            '${state.history.length} ترجمة على الجهاز',
                            style: textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    QuietButton(
                      label: 'امسح',
                      onPressed: state.history.isEmpty
                          ? null
                          : () => _confirmClear(state),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.x4),
              const SectionLabel('حول'),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const BrandMark(size: 36),
                        const SizedBox(width: Space.x3),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('لهجة', style: textTheme.titleMedium),
                            Text(
                              'الإصدار ${AppConfig.version}',
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.x3),
                    Text(
                      'الترجمة بتتم على حسابك انت، بمفتاحك انت. مفيش سيرفر بيعدّي عليه كلامك غير المزوّد اللي اخترته.',
                      style: textTheme.bodySmall?.copyWith(color: c.inkSoft),
                    ),
                    const SizedBox(height: Space.x3),
                    GestureDetector(
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: 'لهجة',
                        applicationVersion: AppConfig.version,
                      ),
                      child: Text(
                        'التراخيص',
                        style: textTheme.labelMedium?.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.x6),
            ],
          ),
        );
      },
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({
    required this.provider,
    required this.open,
    required this.onToggleOpen,
    required this.keyController,
    required this.baseController,
    required this.modelController,
    required this.reveal,
    required this.onReveal,
    required this.testMessage,
    required this.onTest,
    required this.onKeyChanged,
    required this.onBaseChanged,
    required this.onModelChanged,
    required this.onEnabled,
  });

  final ProviderConfig provider;
  final bool open;
  final VoidCallback onToggleOpen;
  final TextEditingController keyController;
  final TextEditingController baseController;
  final TextEditingController modelController;
  final bool reveal;
  final VoidCallback onReveal;
  final String? testMessage;
  final VoidCallback onTest;
  final ValueChanged<String> onKeyChanged;
  final ValueChanged<String> onBaseChanged;
  final ValueChanged<String> onModelChanged;
  final ValueChanged<bool> onEnabled;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final status = provider.ready
        ? ('جاهز')
        : (provider.enabled ? 'محتاج مفتاح' : 'مقفول');
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(Radii.lg),
            onTap: onToggleOpen,
            child: Padding(
              padding: const EdgeInsets.all(Space.x4),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: provider.ready ? c.successSoft : c.surfaceAlt,
                      borderRadius: BorderRadius.circular(Radii.sm),
                    ),
                    child: Icon(
                      provider.id == 'gemini'
                          ? LucideIcons.sparkles
                          : provider.id == 'koscompute'
                              ? LucideIcons.server
                              : LucideIcons.plug,
                      size: 17,
                      color: provider.ready ? c.success : c.inkFaint,
                    ),
                  ),
                  const SizedBox(width: Space.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(provider.label, style: textTheme.titleSmall),
                        Text(
                          status,
                          style: textTheme.labelSmall?.copyWith(
                            color: provider.ready ? c.success : c.inkFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: provider.enabled,
                    onChanged: onEnabled,
                    activeThumbColor: c.primary,
                  ),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      LucideIcons.chevronDown,
                      size: 18,
                      color: c.inkFaint,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState:
                open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.x4,
                0,
                Space.x4,
                Space.x4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: c.line, height: 1),
                  const SizedBox(height: Space.x3),
                  Text('المفتاح', style: textTheme.labelMedium),
                  const SizedBox(height: Space.x1),
                  TextField(
                    controller: keyController,
                    obscureText: !reveal,
                    autocorrect: false,
                    enableSuggestions: false,
                    style: textTheme.bodySmall,
                    onChanged: onKeyChanged,
                    decoration: InputDecoration(
                      hintText: 'الصق المفتاح هنا',
                      suffixIcon: IconButton(
                        icon: Icon(
                          reveal ? LucideIcons.eyeOff : LucideIcons.eye,
                          size: 17,
                          color: c.inkFaint,
                        ),
                        onPressed: onReveal,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: Space.x3,
                        vertical: Space.x3,
                      ),
                    ),
                  ),
                  if (provider.keyUrl.isNotEmpty) ...[
                    const SizedBox(height: Space.x1),
                    GestureDetector(
                      onTap: () async {
                        await Clipboard.setData(
                          ClipboardData(text: 'https://${provider.keyUrl}'),
                        );
                        if (context.mounted) {
                          showToast(context, 'اتنقل اللينك');
                        }
                      },
                      child: Row(
                        children: [
                          Icon(LucideIcons.link, size: 13, color: c.primary),
                          const SizedBox(width: 5),
                          Text(
                            provider.keyUrl,
                            style: textTheme.labelSmall?.copyWith(
                              color: c.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: Space.x3),
                  Text('عنوان الـ API', style: textTheme.labelMedium),
                  const SizedBox(height: Space.x1),
                  TextField(
                    controller: baseController,
                    style: textTheme.bodySmall,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    autocorrect: false,
                    enableSuggestions: false,
                    onChanged: onBaseChanged,
                    decoration: const InputDecoration(
                      hintText: 'https://…/v1',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: Space.x3,
                        vertical: Space.x3,
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.x3),
                  Text('الموديل', style: textTheme.labelMedium),
                  const SizedBox(height: Space.x1),
                  TextField(
                    controller: modelController,
                    style: textTheme.bodySmall,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    autocorrect: false,
                    enableSuggestions: false,
                    onChanged: onModelChanged,
                    decoration: const InputDecoration(
                      hintText: 'اسم الموديل',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: Space.x3,
                        vertical: Space.x3,
                      ),
                    ),
                  ),
                  if (provider.hint.isNotEmpty) ...[
                    const SizedBox(height: Space.x2),
                    Text(
                      provider.hint,
                      style: textTheme.labelSmall,
                    ),
                  ],
                  const SizedBox(height: Space.x3),
                  Row(
                    children: [
                      QuietButton(
                        label: 'اختبر الاتصال',
                        icon: LucideIcons.plugZap,
                        onPressed: onTest,
                      ),
                      const SizedBox(width: Space.x3),
                      if (testMessage != null)
                        Expanded(
                          child: Text(
                            testMessage == '...' ? 'بيختبر…' : testMessage!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: testMessage == 'شغّال ✓'
                                  ? c.success
                                  : c.danger,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
