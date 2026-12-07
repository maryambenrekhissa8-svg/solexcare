import 'dart:math';

import '../models/composant.dart';
import '../models/installation.dart';
import '../models/intervention.dart';
import '../models/production.dart';

/// Données simulées (le projet n'utilise pas de backend).
class MockData {
  static final Installation installation = Installation(
    reference: 'SLX-2024-0158',
    proprietaire: 'Client Démo',
    adresse: 'Route de Tunis km 5, Sfax',
    latitude: 34.7700,
    longitude: 10.7500,
    puissanceKwc: 4.92,
    typeRaccordement: 'Réseau STEG (BT)',
    dateMiseEnService: DateTime(2024, 3, 15),
    composants: [
      // À REMPLACER par le matériel réellement installé par Solex
      Composant(
        id: 'c1',
        type: TypeComposant.panneau,
        marque: 'JA Solar',
        modele: '410 Wc mono',
        quantite: 12,
        finGarantie: DateTime(2049, 3, 15),
        image: 'assets/images/panneau.jpg',
        lienFabricant: 'https://www.jasolar.com',
      ),
      Composant(
        id: 'c2',
        type: TypeComposant.onduleur,
        marque: 'Huawei',
        modele: 'SUN2000-5KTL',
        quantite: 1,
        finGarantie: DateTime(2034, 3, 15),
        image: 'assets/images/onduleur.jpg',
        lienFabricant: 'https://solar.huawei.com',
      ),
      Composant(
        id: 'c3',
        type: TypeComposant.structure,
        marque: 'Aluminium',
        modele: 'Toit terrasse 15°',
        quantite: 1,
        finGarantie: DateTime(2034, 3, 15),
      ),
      Composant(
        id: 'c4',
        type: TypeComposant.protection,
        marque: 'Coffret AC/DC',
        modele: 'Parafoudre + disjoncteurs',
        quantite: 1,
        finGarantie: DateTime(2026, 3, 15),
      ),
      Composant(
        id: 'c5',
        type: TypeComposant.compteur,
        marque: 'STEG',
        modele: 'Bidirectionnel',
        quantite: 1,
        finGarantie: DateTime(2030, 3, 15),
      ),
    ],
  );

  /// Production et consommation des 30 derniers jours.
  static final List<ProductionJour> production = _genererProduction();

  static List<ProductionJour> _genererProduction() {
    final random = Random(42); // graine fixe : mêmes valeurs à chaque lancement
    final now = DateTime.now();
    final aujourdHui = DateTime(now.year, now.month, now.day);
    return List.generate(30, (i) {
      final date = aujourdHui.subtract(Duration(days: 29 - i));
      final ensoleillement = 0.55 + random.nextDouble() * 0.45; // 55 % à 100 %
      final production = installation.puissanceKwc * 4.5 * ensoleillement; // ~4,5 h plein soleil
      final consommation = 12 + random.nextDouble() * 7; // 12 à 19 kWh / jour
      return ProductionJour(
        date: date,
        energieKwh: double.parse(production.toStringAsFixed(1)),
        consommationKwh: double.parse(consommation.toStringAsFixed(1)),
      );
    });
  }

  /// Historique initial des interventions.
  static final List<Intervention> interventions = [
    Intervention(
      id: 'INT-004',
      type: TypeIntervention.baisseProduction,
      description: 'La production a nettement baissé depuis une semaine.',
      urgence: Urgence.moyenne,
      statut: StatutIntervention.planifiee,
      dateDemande: DateTime.now().subtract(const Duration(days: 2)),
      dateRdv: DateTime.now().add(const Duration(days: 3)),
      creneau: 'Matin · 8h – 12h',
      technicien: 'Équipe technique Solex',
      equipement: 'Huawei SUN2000-5KTL',
    ),
    Intervention(
      id: 'INT-003',
      type: TypeIntervention.nettoyage,
      description: 'Nettoyage des panneaux (poussière et sable).',
      urgence: Urgence.faible,
      statut: StatutIntervention.terminee,
      dateDemande: DateTime(2026, 9, 10),
      dateRdv: DateTime(2026, 9, 14),
      creneau: 'Après-midi · 14h – 17h',
      technicien: 'Équipe technique Solex',
    ),
    Intervention(
      id: 'INT-002',
      type: TypeIntervention.onduleur,
      description: "Code d'erreur affiché sur l'écran de l'onduleur.",
      urgence: Urgence.haute,
      statut: StatutIntervention.terminee,
      dateDemande: DateTime(2026, 5, 2),
      dateRdv: DateTime(2026, 5, 3),
      creneau: 'Matin · 8h – 12h',
      technicien: 'Équipe technique Solex',
      equipement: 'Huawei SUN2000-5KTL',
    ),
    Intervention(
      id: 'INT-001',
      type: TypeIntervention.maintenancePreventive,
      description: 'Visite de contrôle annuelle.',
      urgence: Urgence.faible,
      statut: StatutIntervention.annulee,
      dateDemande: DateTime(2025, 3, 1),
    ),
  ];
}
