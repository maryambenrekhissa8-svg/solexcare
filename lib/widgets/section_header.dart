import 'package:flutter/material.dart';

/// Titre de section avec sous-titre et action optionnels.
class SectionHeader extends StatelessWidget {
  final String titre;
  final String? sousTitre;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.titre,
    this.sousTitre,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre, style: theme.textTheme.titleMedium),
                if (sousTitre != null) ...[
                  const SizedBox(height: 2),
                  Text(sousTitre!, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}
