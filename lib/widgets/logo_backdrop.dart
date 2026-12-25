import 'package:flutter/material.dart';

/// Shows the SpendWise logo very faintly behind [child].
class LogoBackdrop extends StatelessWidget {
  const LogoBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Center(
          child: Opacity(
            opacity: 0.07,
            child: Image.asset(
              'assets/logo.png',
              width: 220,
              excludeFromSemantics: true,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
