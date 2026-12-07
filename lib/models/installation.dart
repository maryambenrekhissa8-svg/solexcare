import 'composant.dart';

/// Installation photovoltaïque d'un client.
class Installation {
  final String reference;
  final String proprietaire;
  final String adresse;
  final double latitude;
  final double longitude;
  final double puissanceKwc;
  final String typeRaccordement;
  final DateTime dateMiseEnService;
  final List<Composant> composants;

  const Installation({
    required this.reference,
    required this.proprietaire,
    required this.adresse,
    required this.latitude,
    required this.longitude,
    required this.puissanceKwc,
    required this.typeRaccordement,
    required this.dateMiseEnService,
    required this.composants,
  });

  int get nombrePanneaux => composants
      .where((c) => c.type == TypeComposant.panneau)
      .fold(0, (total, c) => total + c.quantite);

  Composant? get onduleur {
    for (final c in composants) {
      if (c.type == TypeComposant.onduleur) return c;
    }
    return null;
  }
}
