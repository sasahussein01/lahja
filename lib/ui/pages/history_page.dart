import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/arabic.dart';
import '../../core/tokens.dart';
import '../../models/translation.dart';
import '../../state/app_state.dart';
import '../widgets/backdrop.dart';
import '../widgets/common.dart';
import 'detail_page.dart';
import 'home_shell.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.state});

  final AppState state;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<TranslationEntry> _filtered(List<TranslationEntry> all) {
    final q = _query.trim();
    if (q.isEmpty) return all;
    return all
        .where((e) => e.source.contains(q) || e.output.contains(q))
        .toList();
  }

  String _dayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'النهاردة';
    if (diff == 1) return 'امبارح';
    if (diff < 7) return 'آخر أسبوع';
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _confirmClear() async {
    final c = AppColors.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('مسح كل السجل؟'),
        content: const Text('كل الترجمات المحفوظة على الجهاز هتتمسح. مش هينفع نرجّعها.'),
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
    if (confirmed == true) {
      await widget.state.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final entries = _filtered(state.history);

        final groups = <String, List<TranslationEntry>>{};
        for (final entry in entries) {
          groups.putIfAbsent(_dayLabel(entry.createdAt), () => []).add(entry);
        }

        return SafeArea(
          bottom: false,
          child: AppBackdrop(
            child: ListView(
            padding: pagePadding,
            children: [
              const SizedBox(height: Space.x2),
              PageHeader(
                title: 'السجل',
                subtitle: state.history.isEmpty
                    ? 'كل ترجمة بتتحفظ على جهازك'
                    : savedTranslationsLabel(state.history.length),
                trailing: state.history.isEmpty
                    ? null
                    : IconSquare(
                        icon: LucideIcons.trash2,
                        tooltip: 'امسح السجل',
                        onTap: _confirmClear,
                        size: 40,
                        iconSize: 18,
                      ),
              ),
              const SizedBox(height: Space.x4),
              if (state.history.isNotEmpty) ...[
                TextField(
                  controller: _search,
                  style: textTheme.bodyMedium,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'دوّر في السجل…',
                    prefixIcon: Icon(
                      LucideIcons.search,
                      size: 18,
                      color: c.inkFaint,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: Icon(
                              LucideIcons.x,
                              size: 17,
                              color: c.inkFaint,
                            ),
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = '');
                            },
                          ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: Space.x3,
                    ),
                  ),
                ),
                const SizedBox(height: Space.x4),
              ],
              if (entries.isEmpty) _emptyState(state.history.isEmpty),
              for (final group in groups.entries) ...[
                SectionLabel(group.key),
                const SizedBox(height: Space.x1),
                for (final entry in group.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.x2),
                    child: _HistoryTile(
                      entry: entry,
                      onTap: () => Navigator.of(context).push(
                        appRoute(
                          DetailPage(state: state, entry: entry),
                        ),
                      ),
                      onDelete: () => state.deleteEntry(entry.id),
                    ),
                  ),
                const SizedBox(height: Space.x3),
              ],
              barSpacer,
            ],
          ),
          ),
        );
      },
    );
  }

  Widget _emptyState(bool nothingSaved) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: Space.x7),
      child: Column(
        children: [
          const EmptyArt(size: 96),
          const SizedBox(height: Space.x4),
          Text(
            nothingSaved ? 'السجل لسه فاضي' : 'مفيش نتايج للبحث ده',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            nothingSaved
                ? 'كل ترجمة تعملها هتتحفظ هنا وتشتغل من غير نت.'
                : 'جرّب كلمة تانية.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: c.inkFaint),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final TranslationEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: Space.x5),
        decoration: BoxDecoration(
          color: c.dangerSoft,
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
        child: Icon(LucideIcons.trash2, size: 19, color: c.danger),
      ),
      child: SurfaceCard(
        onTap: onTap,
        padding: const EdgeInsets.all(Space.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Tag(label: entry.dialect.short),
                const Spacer(),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    _time(entry.createdAt),
                    style: textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.x2),
            Text(
              entry.source,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(color: c.inkSoft),
            ),
            const SizedBox(height: 3),
            Text(
              entry.output,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                color: c.ink,
                fontWeight: FontWeight.w600,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _time(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour >= 12 ? 'م' : 'ص';
    return '$hour:$minute $suffix';
  }
}
