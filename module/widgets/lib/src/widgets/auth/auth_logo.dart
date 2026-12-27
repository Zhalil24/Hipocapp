import 'package:flutter/material.dart';

/// Small app logo above the login and register forms on phones.
class AuthLogo extends StatelessWidget {
  const AuthLogo({required this.image, super.key});

  final Widget image;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.square(dimension: 72, child: image),
    );
  }
}
