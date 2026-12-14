import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tokens.dart';
import '../../models/translation.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.state, required this.entry});

  final AppState state;
  final TranslationEntry entry;

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    showToast(context, 'اتنقلت للكليب بورد');
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            const SizedBox(height: Space.x2),
            PageHeader(
              title: entry.dialect.full,
              subtitle: _date(entry.createdAt),
              leading: IconSquare(
                icon: LucideIcons.arrowRight,
                tooltip: 'رجوع',
                onTap: () => Navigator.of(context).pop(),
              ),
              trailing: IconSquare(
                icon: LucideIcons.trash2,
                tooltip: 'امسح الترجمة',
                onTap: () async {
                  await state.deleteEntry(entry.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ),
            const SizedBox(height: Space.x5),
            _Block(
              label: 'بالمصري',
              text: entry.source,
              muted: true,
              onCopy: () => _copy(context, entry.source),
            ),
            const SizedBox(height: Space.x3),
            _Block(
              label: entry.dialect.full,
              text: entry.output,
              onCopy: () => _copy(context, entry.output),
            ),
            const SizedBox(height: Space.x5),
            Row(
              children: [
                Expanded(
                  child: QuietButton(
                    label: 'انسخ الترجمة',
                    icon: LucideIcons.copy,
                    expand: true,
                    onPressed: () => _copy(context, entry.output),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.x2),
            Text(
              entry.model == null ? '' : 'الموديل: ${entry.model}',
              style: textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _date(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour >= 12 ? 'م' : 'ص';
    return '${date.day}/${date.month}/${date.year} · $hour:$minute $suffix';
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.label,
    required this.text,
    required this.onCopy,
    this.muted = false,
  });

  final String label;
  final String text;
  final VoidCallback onCopy;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(
        Space.x4,
        Space.x3,
        Space.x4,
        Space.x4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: textTheme.labelMedium),
              const Spacer(),
              IconSquare(
                icon: LucideIcons.copy,
                tooltip: 'نسخ',
                onTap: onCopy,
                size: 32,
                iconSize: 15,
                background: Colors.transparent,
              ),
            ],
          ),
          const SizedBox(height: Space.x1),
          SelectableText(
            text,
            style: muted
                ? textTheme.bodyLarge?.copyWith(color: c.inkSoft)
                : textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
