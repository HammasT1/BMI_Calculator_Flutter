import 'dart:math';

import 'package:flutter/material.dart';

/// Centres [child] on the screen, and lets it scroll when there isn't room
/// (e.g. the keyboard is open, a small phone, or landscape).
class ScrollableCentered extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const ScrollableCentered(
    this.child, {
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: max(0, constraints.maxHeight - padding.vertical),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
