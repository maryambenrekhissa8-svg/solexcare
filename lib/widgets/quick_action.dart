import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Bouton rond de raccourci (tableau de bord, profil).
class QuickAction extends StatelessWidget {
  final IconData icone;
  final String libelle;
  final VoidCallback onTap;
  final Color couleur;

  const QuickAction({
    super.key,
    required this.icone,
    required this.libelle,
    required this.onTap,
    this.couleur = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: couleur.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icone, color: couleur),
            ),
            const SizedBox(height: 8),
            Text(
              libelle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
