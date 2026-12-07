import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Affichage quand une liste est vide.
class EmptyState extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String message;

  const EmptyState({
    super.key,
    required this.icone,
    required this.titre,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.secondarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icone, size: 32, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(titre, style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
