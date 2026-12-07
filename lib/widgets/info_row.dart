import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Ligne « icône · libellé ……… valeur » utilisée dans les fiches détaillées.
class InfoRow extends StatelessWidget {
  final IconData icone;
  final String libelle;
  final String valeur;

  const InfoRow({
    super.key,
    required this.icone,
    required this.libelle,
    required this.valeur,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text(libelle, style: theme.textTheme.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              valeur,
              textAlign: TextAlign.right,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
