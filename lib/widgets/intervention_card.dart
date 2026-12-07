import 'package:flutter/material.dart';

import '../models/intervention.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'intervention_style.dart';
import 'status_badge.dart';

/// Carte d'une intervention dans l'historique.
/// Appui simple → détail ; appui prolongé → menu d'actions.
class InterventionCard extends StatelessWidget {
  final Intervention intervention;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const InterventionCard({
    super.key,
    required this.intervention,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleur = InterventionStyle.couleurStatut(intervention.statut);
    final date = intervention.dateRdv ?? intervention.dateDemande;

    return AppCard(
      onTap: onTap,
      onLongPress: onLongPress,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: couleur.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(InterventionStyle.iconeType(intervention.type), color: couleur),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  intervention.type.libelle,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  intervention.description,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${intervention.id} · ${Fmt.date(date)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(statut: intervention.statut),
        ],
      ),
    );
  }
}
