import 'package:flutter/material.dart';
import 'package:outbreak_dashboard/theme/app_theme.dart';

/// A glassmorphism-style card with optional gradient overlay.
class GlassCard extends StatelessWidget {
  final Widget child;
  final LinearGradient? gradient;
  final EdgeInsets? margin;

  const GlassCard({
    super.key,
    required this.child,
    this.gradient,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        gradient: gradient ??
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.card.withOpacity(0.8),
                AppTheme.card.withOpacity(0.6),
              ],
            ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: gradient != null
              ? Colors.white.withOpacity(0.15)
              : AppTheme.divider.withOpacity(0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: child,
      ),
    );
  }
}
