import 'package:flutter/material.dart';

/// One onboarding page: illustration on top, title and text below.
class IntroductionPage extends StatelessWidget {
  const IntroductionPage({
    required this.illustration,
    required this.title,
    required this.body,
    super.key,
  });

  final Widget illustration;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Center(child: AspectRatio(aspectRatio: 1, child: illustration)),
        ),
        Expanded(
          flex: 2,
          // Scrolls instead of overflowing on small phones or with large text.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 8, 32, 16),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
