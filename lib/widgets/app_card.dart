import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Carte de base de l'application : coins arrondis, bordure fine, ombre légère,
/// effet d'encre (InkWell) quand elle est cliquable.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color color;
  final bool ombre;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
    this.color = Colors.white,
    this.ombre = true,
  });

  @override
  Widget build(BuildContext context) {
    final rayon = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(
        borderRadius: rayon,
        boxShadow: ombre ? AppShadows.soft : null,
      ),
      child: Material(
        color: color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: rayon,
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
