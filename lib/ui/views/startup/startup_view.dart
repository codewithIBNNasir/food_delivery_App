import 'dart:async';

import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/startup_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:stacked/stacked.dart';

class StartupView extends StatelessWidget {
  const StartupView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<StartupViewModel>.reactive(
      viewModelBuilder: StartupViewModel.new,
      onViewModelReady: (model) => model.initialise(),
      builder: (context, model, child) => ScreenScaffold(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const BrandShowcase(
                  markSize: 138,
                  badgeText: 'Fresh drop',
                ).animate().scale(duration: 560.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 28),
                const BrandWordmark(
                  caption: 'Fast food delivery with a warm modern edge',
                  center: true,
                ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.08),
                const SizedBox(height: 22),
                const _AnimatedStatusText(),
                const SizedBox(height: 18),
                Container(
                      width: 140,
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.14),
                      ),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: 0.55,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF6B3D), Color(0xFFFFA94D)],
                            ),
                          ),
                        ),
                      ),
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .shimmer(duration: 1000.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedStatusText extends StatefulWidget {
  const _AnimatedStatusText();

  @override
  State<_AnimatedStatusText> createState() => _AnimatedStatusTextState();
}

class _AnimatedStatusTextState extends State<_AnimatedStatusText> {
  static const _messages = [
    'Hot meals, fast drop',
    'Track every order live',
    'Fresh cravings, one tap away',
  ];

  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1450), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _index = (_index + 1) % _messages.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.18),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Text(
        _messages[_index],
        key: ValueKey(_messages[_index]),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
