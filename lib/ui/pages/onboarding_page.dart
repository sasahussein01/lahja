import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tokens.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.state});

  final AppState state;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _index = 0;

  static const List<_Slide> _slides = [
    _Slide(
      icon: LucideIcons.penLine,
      title: 'اكتب زي ما بتتكلم',
      body: 'مفيش فصحى ومفيش تكلف. اكتب بالمصري العادي، زي ما بتبعت لصاحبك.',
    ),
    _Slide(
      icon: LucideIcons.languages,
      title: 'اختار الدارجة',
      body: 'مغربي ولا جزائري. بدّل بينهم بضغطة، والترجمة بتطلع بكلام أهل البلد.',
    ),
    _Slide(
      icon: LucideIcons.history,
      title: 'كل حاجة محفوظة',
      body: 'كل ترجمة بتتحفظ على جهازك، ترجع لها في أي وقت وتشتغل حتى من غير نت.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _slides.length - 1) {
      widget.state.completeOnboarding();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isLast = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.x5,
            Space.x4,
            Space.x5,
            Space.x5,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const BrandMark(size: 38),
                  const SizedBox(width: Space.x3),
                  Text(
                    'لهجة',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => widget.state.completeOnboarding(),
                    child: Text(
                      'تخطي',
                      style: TextStyle(color: c.inkFaint),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _SlideView(slide: _slides[i]),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _index ? c.primary : c.line,
                        borderRadius: BorderRadius.circular(Radii.pill),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Space.x5),
              PrimaryButton(
                label: isLast ? 'يلا نبدأ' : 'التالي',
                icon: isLast ? LucideIcons.check : LucideIcons.arrowLeft,
                onPressed: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 168,
          height: 168,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(Radii.xl),
            border: Border.all(color: c.line),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                right: 18,
                top: 18,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: c.primary.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: 22,
                bottom: 26,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: c.primary.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Icon(slide.icon, size: 62, color: c.primary),
            ],
          ),
        ),
        const SizedBox(height: Space.x6),
        Text(
          slide.title,
          textAlign: TextAlign.center,
          style: textTheme.displaySmall?.copyWith(fontSize: 26),
        ),
        const SizedBox(height: Space.x3),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.x4),
          child: Text(
            slide.body,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: c.inkSoft,
              height: 1.8,
            ),
          ),
        ),
      ],
    );
  }
}
