import 'package:flutter/material.dart';

import '../models/intervention.dart';
import 'intervention_style.dart';

/// Pastille colorée indiquant le statut d'une intervention.
class StatusBadge extends StatelessWidget {
  final StatutIntervention statut;

  const StatusBadge({super.key, required this.statut});

  @override
  Widget build(BuildContext context) {
    final couleur = InterventionStyle.couleurStatut(statut);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: couleur, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            statut.libelle,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: couleur),
          ),
        ],
      ),
    );
  }
}
