import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/config/app_environment.dart';

class CustomCircleAvatar extends StatefulWidget {
  const CustomCircleAvatar({
    super.key,
    required this.imageURL,
    required this.radius,
    this.icon = Icons.person,
    this.backgroundColor = const Color(0xFFBDBDBD),
  });

  final String imageURL;
  final double radius;
  final IconData icon;
  final Color backgroundColor;

  @override
  State<CustomCircleAvatar> createState() => _CustomCircleAvatarState();
}

class _CustomCircleAvatarState extends State<CustomCircleAvatar> {
  // Set when the image cannot be loaded (missing file, network error); the default icon is shown instead.
  bool _failed = false;

  @override
  void didUpdateWidget(covariant CustomCircleAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageURL != widget.imageURL) _failed = false;
  }

  @override
  Widget build(BuildContext context) {
    var path = widget.imageURL.trim().replaceAll(r'\', '/');
    if (path.startsWith('/')) path = path.substring(1);
    final showImage = path.isNotEmpty && !_failed;

    return CircleAvatar(
      radius: widget.radius,
      backgroundColor: widget.backgroundColor,
      backgroundImage: showImage ? NetworkImage('${AppEnvironmentItems.baseUrl.value}$path') : null,
      onBackgroundImageError: showImage
          ? (_, __) {
              if (mounted) setState(() => _failed = true);
            }
          : null,
      child: showImage ? null : Icon(widget.icon, size: widget.radius),
    );
  }
}
