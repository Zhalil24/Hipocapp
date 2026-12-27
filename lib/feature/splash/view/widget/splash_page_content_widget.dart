import 'package:flutter/material.dart';
import 'package:gen/gen.dart';

/// Shown for a moment after the native splash, while the session and theme are read.
class SplashPageContentWidget extends StatelessWidget {
  const SplashPageContentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 120,
            child: Assets.images.logo.image(package: 'gen', excludeFromSemantics: true),
          ),
          const SizedBox(height: 20),
          Text(
            'HipocApp',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 32),
          const SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ],
      ),
    );
  }
}
