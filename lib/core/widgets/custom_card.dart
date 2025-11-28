
import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final double elevation;
  final EdgeInsets padding;
  final Color? color;
  final double borderRadius;
  final VoidCallback? onTap;

  CustomCard({
    super.key,
    required this.child,
    this.elevation = 2,
    this.padding = const EdgeInsets.all(6),
    this.color,
    this.borderRadius = 6,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      elevation: elevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
