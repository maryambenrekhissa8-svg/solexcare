/// Bilan énergétique d'une journée : production solaire et consommation du foyer.
class ProductionJour {
  final DateTime date;
  final double energieKwh; // énergie produite par les panneaux
  final double consommationKwh; // énergie consommée par le foyer

  const ProductionJour({
    required this.date,
    required this.energieKwh,
    required this.consommationKwh,
  });

  /// Économie estimée (en dinars) selon le tarif du kWh.
  double economie(double tarifKwh) => energieKwh * tarifKwh;

  /// Part de la consommation couverte par le solaire (entre 0 et 1).
  double get couverture {
    if (consommationKwh <= 0) return 0;
    final ratio = energieKwh / consommationKwh;
    return ratio > 1 ? 1.0 : ratio;
  }
}
