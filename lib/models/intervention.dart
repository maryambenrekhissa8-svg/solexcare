enum TypePanne { onduleur, panneaux, cablage, baisseProduction, autre }

enum Urgence { faible, moyenne, haute }

enum StatutIntervention { enAttente, planifiee, enCours, terminee, annulee }

extension TypePanneX on TypePanne {
  String get libelle => switch (this) {
        TypePanne.onduleur => 'Panne onduleur',
        TypePanne.panneaux => 'Panneaux endommagés / sales',
        TypePanne.cablage => 'Problème de câblage',
        TypePanne.baisseProduction => 'Baisse de production',
        TypePanne.autre => 'Autre',
      };
}

extension UrgenceX on Urgence {
  String get libelle => switch (this) {
        Urgence.faible => 'Faible',
        Urgence.moyenne => 'Moyenne',
        Urgence.haute => 'Haute',
      };
}

extension StatutInterventionX on StatutIntervention {
  String get libelle => switch (this) {
        StatutIntervention.enAttente => 'En attente',
        StatutIntervention.planifiee => 'Planifiée',
        StatutIntervention.enCours => 'En cours',
        StatutIntervention.terminee => 'Terminée',
        StatutIntervention.annulee => 'Annulée',
      };
}

/// Demande de maintenance ou de dépannage d'un client.
class Intervention {
  final String id;
  final TypePanne typePanne;
  final String description;
  final Urgence urgence;
  final StatutIntervention statut;
  final DateTime dateDemande;
  final DateTime? dateRdv;
  final String? creneau; // ex. "Matin (8h-12h)"
  final String? technicien;
  final bool disponibleWeekend;

  const Intervention({
    required this.id,
    required this.typePanne,
    required this.description,
    required this.urgence,
    required this.statut,
    required this.dateDemande,
    this.dateRdv,
    this.creneau,
    this.technicien,
    this.disponibleWeekend = false,
  });

  /// Copie de l'intervention avec certains champs modifiés (ex. annulation).
  Intervention copyWith({StatutIntervention? statut, DateTime? dateRdv, String? technicien}) {
    return Intervention(
      id: id,
      typePanne: typePanne,
      description: description,
      urgence: urgence,
      statut: statut ?? this.statut,
      dateDemande: dateDemande,
      dateRdv: dateRdv ?? this.dateRdv,
      creneau: creneau,
      technicien: technicien ?? this.technicien,
      disponibleWeekend: disponibleWeekend,
    );
  }
}