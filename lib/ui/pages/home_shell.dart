import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tokens.dart';
import '../../state/app_state.dart';
import '../widgets/backdrop.dart';
import '../widgets/glass.dart';
import 'settings_page.dart';
import 'translate_page.dart';
import 'history_page.dart';

/// The three destinations, in a floating glass bar that the page scrolls behind.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});

  final AppState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _go(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: AppBackdrop(
        child: Stack(
          children: [
            IndexedStack(
              index: _index,
              children: [
                TranslatePage(state: widget.state, onNavigate: _go),
                HistoryPage(state: widget.state),
                SettingsPage(state: widget.state, embedded: true),
              ],
            ),
            Positioned(
              left: Space.x4,
              right: Space.x4,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Space.x3),
                  child: GlassBar(
                    child: Row(
                      children: [
                        _NavItem(
                          icon: LucideIcons.languages,
                          label: 'ترجمة',
                          selected: _index == 0,
                          onTap: () => _go(0),
                        ),
                        _NavItem(
                          icon: LucideIcons.history,
                          label: 'السجل',
                          selected: _index == 1,
                          onTap: () => _go(1),
                        ),
                        _NavItem(
                          icon: LucideIcons.settings2,
                          label: 'الإعدادات',
                          selected: _index == 2,
                          onTap: () => _go(2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.md),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.x4,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? c.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: selected ? c.primary : c.inkFaint,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'PlexArabic',
                      fontSize: 11.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? c.primary : c.inkFaint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a page with the app's one transition: a short slide plus fade.
Route<T> appRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Shared page header for the non-tab screens.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: Space.x3)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.headlineSmall),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: textTheme.bodySmall?.copyWith(color: c.inkFaint),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Room at the bottom of every scrollable page for the floating bar.
const SizedBox barSpacer = SizedBox(height: 108);

/// Small helper so every screen uses the same page padding.
const EdgeInsets pagePadding = EdgeInsets.fromLTRB(
  Space.x5,
  Space.x2,
  Space.x5,
  Space.x6,
);
