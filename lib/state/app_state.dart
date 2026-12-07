import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../data/mock_data.dart';
import '../data/solex_info.dart';
import '../models/composant.dart';
import '../models/installation.dart';
import '../models/intervention.dart';
import '../models/production.dart';
import '../utils/formatters.dart';

/// État global et réactif de l'application (ChangeNotifier).
/// Toute modification appelle notifyListeners() : les écrans abonnés se reconstruisent.
class AppState extends ChangeNotifier {
  AppState() : _interventions = List.of(MockData.interventions);

  final Installation installation = MockData.installation;
  final List<ProductionJour> production = MockData.production;
  final List<Intervention> _interventions;

  int _prochainNumero = 5;
  bool _notificationsPannes = true;
  bool _rapportMensuel = false;

  // ---------------------------------------------------------------------------
  // Interventions
  // ---------------------------------------------------------------------------

  List<Intervention> get interventions => List.unmodifiable(_interventions);

  List<Intervention> get interventionsActives =>
      _interventions.where((i) => i.statut.estActive).toList();

  /// Prochain rendez-vous à venir (ou null).
  Intervention? get prochainRendezVous {
    final hier = DateTime.now().subtract(const Duration(days: 1));
    final aVenir = _interventions
        .where((i) => i.statut.estActive && i.dateRdv != null && i.dateRdv!.isAfter(hier))
        .toList()
      ..sort((a, b) => a.dateRdv!.compareTo(b.dateRdv!));
    return aVenir.isEmpty ? null : aVenir.first;
  }

  Intervention? parId(String id) {
    for (final i in _interventions) {
      if (i.id == id) return i;
    }
    return null;
  }

  String nouvelIdentifiant() {
    final id = 'INT-${_prochainNumero.toString().padLeft(3, '0')}';
    _prochainNumero++;
    return id;
  }

  void ajouterIntervention(Intervention intervention) {
    _interventions.insert(0, intervention);
    notifyListeners();
  }

  void annulerIntervention(String id) {
    final index = _interventions.indexWhere((i) => i.id == id);
    if (index == -1) return;
    _interventions[index] = _interventions[index].copyWith(statut: StatutIntervention.annulee);
    notifyListeners();
  }

  /// Retire l'intervention de la liste et renvoie sa position (pour « Annuler »).
  int archiverIntervention(Intervention intervention) {
    final index = _interventions.indexOf(intervention);
    if (index != -1) {
      _interventions.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restaurerIntervention(Intervention intervention, int index) {
    final position = math.min(math.max(index, 0), _interventions.length);
    _interventions.insert(position, intervention);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Équipements
  // ---------------------------------------------------------------------------

  void basculerFavori(Composant composant) {
    composant.favori = !composant.favori;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Préférences
  // ---------------------------------------------------------------------------

  bool get notificationsPannes => _notificationsPannes;
  bool get rapportMensuel => _rapportMensuel;

  void setNotificationsPannes(bool valeur) {
    _notificationsPannes = valeur;
    notifyListeners();
  }

  void setRapportMensuel(bool valeur) {
    _rapportMensuel = valeur;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Statistiques énergétiques
  // ---------------------------------------------------------------------------

  ProductionJour get aujourdHui => production.last;
  ProductionJour get hier => production[production.length - 2];

  List<ProductionJour> derniersJours(int nombre) =>
      production.sublist(production.length - nombre);

  double productionTotale(int jours) =>
      derniersJours(jours).fold(0.0, (total, p) => total + p.energieKwh);

  double consommationTotale(int jours) =>
      derniersJours(jours).fold(0.0, (total, p) => total + p.consommationKwh);

  double economies(int jours) => productionTotale(jours) * SolexInfo.tarifKwh;

  double co2Evite(int jours) => productionTotale(jours) * SolexInfo.facteurCo2;

  double get economiesDuMois {
    final now = DateTime.now();
    return production
        .where((p) => p.date.month == now.month && p.date.year == now.year)
        .fold(0.0, (total, p) => total + p.economie(SolexInfo.tarifKwh));
  }

  /// Évolution de la production par rapport à la veille (en %).
  double get tendanceProduction {
    if (hier.energieKwh == 0) return 0;
    return (aujourdHui.energieKwh - hier.energieKwh) / hier.energieKwh * 100;
  }

  /// Puissance instantanée simulée selon l'heure (courbe solaire de 7h à 17h).
  double puissanceInstantanee(DateTime maintenant) {
    final heure = maintenant.hour + maintenant.minute / 60.0;
    if (heure < 7 || heure > 17) return 0;
    final position = (heure - 7) / 10; // 0 → 1 au cours de la journée
    return installation.puissanceKwc * 0.8 * math.sin(math.pi * position);
  }

  /// Texte du rapport partagé via share_plus.
  String rapportProduction(int jours) {
    return 'Rapport SolexCare – $jours derniers jours\n'
        'Installation ${installation.reference} (${Fmt.nombre(installation.puissanceKwc, decimales: 2)} kWc)\n\n'
        '☀️ Production : ${Fmt.kwh(productionTotale(jours))}\n'
        '🏠 Consommation : ${Fmt.kwh(consommationTotale(jours))}\n'
        '💰 Économies estimées : ${Fmt.dinars(economies(jours))}\n'
        '🌱 CO₂ évité : ${Fmt.nombre(co2Evite(jours), decimales: 0)} kg\n\n'
        'Suivi assuré par ${SolexInfo.nom}.';
  }
}

/// Rend l'AppState accessible à tous les écrans (InheritedNotifier).
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// À utiliser dans build() : l'écran se reconstruit quand l'état change.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// À utiliser dans les callbacks (onPressed, onTap…) : lecture sans abonnement.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
