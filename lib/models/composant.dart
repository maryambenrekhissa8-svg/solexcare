/// Types de composants d'une installation photovoltaïque.
enum TypeComposant {
  panneau,
  onduleur,
  structure,
  protection,
  compteur;

  String get libelle => switch (this) {
        TypeComposant.panneau => 'Panneaux solaires',
        TypeComposant.onduleur => 'Onduleur',
        TypeComposant.structure => 'Structure de fixation',
        TypeComposant.protection => 'Coffret de protection',
        TypeComposant.compteur => 'Compteur bidirectionnel',
      };
}

/// Un équipement de l'installation (panneaux, onduleur…).
class Composant {
  final String id;
  final TypeComposant type;
  final String marque;
  final String modele;
  final int quantite;
  final DateTime finGarantie;
  final String? image; // chemin dans assets/images (optionnel)
  final String? lienFabricant; // site du fabricant (optionnel)
  bool favori; // modifié par un double appui

  Composant({
    required this.id,
    required this.type,
    required this.marque,
    required this.modele,
    required this.quantite,
    required this.finGarantie,
    this.image,
    this.lienFabricant,
    this.favori = false,
  });

  bool get sousGarantie => finGarantie.isAfter(DateTime.now());

  String get nomComplet => '$marque $modele';
}
