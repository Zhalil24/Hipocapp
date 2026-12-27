import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';

/// Illustration of the notification page: a bell and two sample notifications that slide in
/// when the page opens. Drawn on the same light panel as the intro images, in both themes.
class IntroductionNotificationPreview extends StatelessWidget {
  const IntroductionNotificationPreview({required this.isActive, super.key});

  final bool isActive;

  static const _panelColor = Color(0xFFCDE8FC);
  static const _accentColor = Color(0xFF2F6FD0);

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        // The intro images have the same empty margin around their panel.
        padding: const EdgeInsets.all(36),
        child: DecoratedBox(
          decoration: BoxDecoration(color: _panelColor, borderRadius: BorderRadius.circular(48)),
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 36,
                    backgroundColor: _accentColor,
                    child: Icon(Icons.notifications_rounded, size: 40, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  _SampleNotification(
                    isActive: isActive,
                    delay: 0,
                    icon: Icons.person_rounded,
                    title: LocaleKeys.introduction_notify_sample_private_title.tr(),
                    body: LocaleKeys.introduction_notify_sample_private_body.tr(),
                  ),
                  const SizedBox(height: 12),
                  _SampleNotification(
                    isActive: isActive,
                    delay: 0.35,
                    icon: Icons.groups_rounded,
                    title: LocaleKeys.introduction_notify_sample_group_title.tr(),
                    body: LocaleKeys.introduction_notify_sample_group_body.tr(),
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

class _SampleNotification extends StatelessWidget {
  const _SampleNotification({
    required this.isActive,
    required this.delay,
    required this.icon,
    required this.title,
    required this.body,
  });

  final bool isActive;

  /// Start of the movement within the animation, 0 to 1.
  final double delay;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 600);
    final curve = Interval(delay, 1, curve: Curves.easeOutCubic);

    return AnimatedSlide(
      offset: isActive ? Offset.zero : const Offset(0, 0.4),
      duration: duration,
      curve: curve,
      child: AnimatedOpacity(
        opacity: isActive ? 1 : 0,
        duration: duration,
        curve: curve,
        child: Container(
          width: 250,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: IntroductionNotificationPreview._panelColor,
                child: Icon(icon, size: 20, color: IntroductionNotificationPreview._accentColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black),
                    ),
                    Text(
                      body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF555555)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
