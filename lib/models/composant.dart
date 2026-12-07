/// Types de composants d'une installation photovoltaïque.
enum TypeComposant { panneau, onduleur, structure, protection, compteur }

extension TypeComposantX on TypeComposant {
  String get libelle => switch (this) {
        TypeComposant.panneau => 'Panneaux solaires',
        TypeComposant.onduleur => 'Onduleur',
        TypeComposant.structure => 'Structure de fixation',
        TypeComposant.protection => 'Coffret de protection',
        TypeComposant.compteur => 'Compteur bidirectionnel',
      };
}

/// Un équipement de l'installation (panneau, onduleur…).
class Composant {
  final String id;
  final TypeComposant type;
  final String marque;
  final String modele;
  final int quantite;
  final DateTime finGarantie;
  final String? image; // chemin dans assets/images (optionnel)
  bool favori; // modifiable par double appui

  Composant({
    required this.id,
    required this.type,
    required this.marque,
    required this.modele,
    required this.quantite,
    required this.finGarantie,
    this.image,
    this.favori = false,
  });

  bool get sousGarantie => finGarantie.isAfter(DateTime.now());
}