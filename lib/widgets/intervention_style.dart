import 'package:flutter/material.dart';

import '../models/intervention.dart';
import '../theme/app_theme.dart';

/// Couleurs et icônes associées aux interventions (séparées du modèle de données).
class InterventionStyle {
  static Color couleurStatut(StatutIntervention statut) => switch (statut) {
        StatutIntervention.enAttente => AppColors.warning,
        StatutIntervention.planifiee => AppColors.info,
        StatutIntervention.enCours => AppColors.secondary,
        StatutIntervention.terminee => AppColors.success,
        StatutIntervention.annulee => AppColors.textSecondary,
      };

  static IconData iconeStatut(StatutIntervention statut) => switch (statut) {
        StatutIntervention.enAttente => Icons.hourglass_empty,
        StatutIntervention.planifiee => Icons.event_available_outlined,
        StatutIntervention.enCours => Icons.engineering_outlined,
        StatutIntervention.terminee => Icons.check_circle_outline,
        StatutIntervention.annulee => Icons.cancel_outlined,
      };

  static IconData iconeType(TypeIntervention type) => switch (type) {
        TypeIntervention.onduleur => Icons.electrical_services_outlined,
        TypeIntervention.panneaux => Icons.solar_power_outlined,
        TypeIntervention.cablage => Icons.cable_outlined,
        TypeIntervention.baisseProduction => Icons.trending_down,
        TypeIntervention.nettoyage => Icons.cleaning_services_outlined,
        TypeIntervention.maintenancePreventive => Icons.handyman_outlined,
        TypeIntervention.diagnostic => Icons.query_stats,
        TypeIntervention.autre => Icons.help_outline,
      };

  static Color couleurUrgence(Urgence urgence) => switch (urgence) {
        Urgence.faible => AppColors.success,
        Urgence.moyenne => AppColors.warning,
        Urgence.haute => AppColors.danger,
      };
}
