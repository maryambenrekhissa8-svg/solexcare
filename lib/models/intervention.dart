/// Types d'interventions : pannes signalées ou rendez-vous de maintenance.
enum TypeIntervention {
  onduleur,
  panneaux,
  cablage,
  baisseProduction,
  nettoyage,
  maintenancePreventive,
  diagnostic,
  autre;

  String get libelle => switch (this) {
        TypeIntervention.onduleur => 'Panne onduleur',
        TypeIntervention.panneaux => 'Panneaux endommagés',
        TypeIntervention.cablage => 'Problème de câblage',
        TypeIntervention.baisseProduction => 'Baisse de production',
        TypeIntervention.nettoyage => 'Nettoyage des panneaux',
        TypeIntervention.maintenancePreventive => 'Maintenance préventive',
        TypeIntervention.diagnostic => 'Diagnostic complet',
        TypeIntervention.autre => 'Autre problème',
      };

  /// Types proposés dans le formulaire « Signaler une panne ».
  static const List<TypeIntervention> pannes = [
    onduleur,
    panneaux,
    cablage,
    baisseProduction,
    autre,
  ];

  /// Motifs proposés dans l'écran « Prendre rendez-vous ».
  static const List<TypeIntervention> motifsRendezVous = [
    maintenancePreventive,
    nettoyage,
    diagnostic,
  ];
}

enum Urgence {
  faible,
  moyenne,
  haute;

  String get libelle => switch (this) {
        Urgence.faible => 'Faible',
        Urgence.moyenne => 'Moyenne',
        Urgence.haute => 'Haute',
      };
}

enum StatutIntervention {
  enAttente,
  planifiee,
  enCours,
  terminee,
  annulee;

  String get libelle => switch (this) {
        StatutIntervention.enAttente => 'En attente',
        StatutIntervention.planifiee => 'Planifiée',
        StatutIntervention.enCours => 'En cours',
        StatutIntervention.terminee => 'Terminée',
        StatutIntervention.annulee => 'Annulée',
      };

  /// Une intervention « active » n'est ni terminée ni annulée.
  bool get estActive =>
      this == StatutIntervention.enAttente ||
      this == StatutIntervention.planifiee ||
      this == StatutIntervention.enCours;

  /// Position dans le suivi (0 à 3), -1 si annulée.
  int get etape => switch (this) {
        StatutIntervention.enAttente => 0,
        StatutIntervention.planifiee => 1,
        StatutIntervention.enCours => 2,
        StatutIntervention.terminee => 3,
        StatutIntervention.annulee => -1,
      };
}

/// Demande de dépannage ou rendez-vous de maintenance d'un client.
class Intervention {
  final String id;
  final TypeIntervention type;
  final String description;
  final Urgence urgence;
  final StatutIntervention statut;
  final DateTime dateDemande;
  final DateTime? dateRdv;
  final String? creneau; // ex. « Matin · 8h – 12h »
  final String? technicien;
  final String? equipement; // équipement concerné (optionnel)
  final bool disponibleWeekend;

  const Intervention({
    required this.id,
    required this.type,
    required this.description,
    required this.urgence,
    required this.statut,
    required this.dateDemande,
    this.dateRdv,
    this.creneau,
    this.technicien,
    this.equipement,
    this.disponibleWeekend = false,
  });

  /// Copie de l'intervention avec certains champs modifiés (ex. annulation).
  Intervention copyWith({
    StatutIntervention? statut,
    DateTime? dateRdv,
    String? creneau,
    String? technicien,
  }) {
    return Intervention(
      id: id,
      type: type,
      description: description,
      urgence: urgence,
      statut: statut ?? this.statut,
      dateDemande: dateDemande,
      dateRdv: dateRdv ?? this.dateRdv,
      creneau: creneau ?? this.creneau,
      technicien: technicien ?? this.technicien,
      equipement: equipement,
      disponibleWeekend: disponibleWeekend,
    );
  }
}
