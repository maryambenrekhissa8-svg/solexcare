import 'package:flutter/material.dart';

import '../data/solex_info.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/energy_charts.dart';
import '../widgets/period_selector.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

/// Suivi énergétique : production, consommation, économies et CO₂ évité.
class EnergieScreen extends StatefulWidget {
  const EnergieScreen({super.key});

  @override
  State<EnergieScreen> createState() => _EnergieScreenState();
}

class _EnergieScreenState extends State<EnergieScreen> {
  static const List<int> _periodes = [7, 30];
  int _selection = 0; // 0 = 7 jours, 1 = 30 jours
  DateTime _miseAJour = DateTime.now();

  int get _jours => _periodes[_selection];

  void _changerPeriode(int index) => setState(() => _selection = index);

  /// Balayage horizontal sur le graphique : gauche → 30 jours, droite → 7 jours.
  void _surBalayage(DragEndDetails details) {
    final vitesse = details.primaryVelocity ?? 0;
    if (vitesse < -200 && _selection == 0) _changerPeriode(1);
    if (vitesse > 200 && _selection == 1) _changerPeriode(0);
  }

  Future<void> _actualiser() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _miseAJour = DateTime.now());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Données actualisées'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final jours = state.derniersJours(_jours);

    // Meilleure journée de la période
    var meilleur = jours.first;
    for (final j in jours) {
      if (j.energieKwh > meilleur.energieKwh) meilleur = j;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Énergie'),
        actions: [
          IconButton(
            tooltip: 'Partager le rapport',
            onPressed: () => ShareService.partager(
              state.rapportProduction(_jours),
              sujet: 'Rapport SolexCare',
            ),
            icon: const Icon(Icons.ios_share),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _actualiser,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            PeriodSelector(
              options: const ['7 jours', '30 jours'],
              selection: _selection,
              onChanged: _changerPeriode,
            ),
            const SizedBox(height: 16),

            // ---------- Indicateurs de la période ----------
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    key: ValueKey('prod$_jours'), // relance l'animation au changement
                    icone: Icons.wb_sunny_outlined,
                    libelle: 'Production',
                    valeur: state.productionTotale(_jours),
                    unite: 'kWh',
                    decimales: 0,
                    couleur: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    key: ValueKey('eco$_jours'),
                    icone: Icons.savings_outlined,
                    libelle: 'Économies estimées',
                    valeur: state.economies(_jours),
                    unite: 'DT',
                    decimales: 3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    key: ValueKey('conso$_jours'),
                    icone: Icons.home_outlined,
                    libelle: 'Consommation',
                    valeur: state.consommationTotale(_jours),
                    unite: 'kWh',
                    decimales: 0,
                    couleur: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    key: ValueKey('co2$_jours'),
                    icone: Icons.eco_outlined,
                    libelle: 'CO₂ évité',
                    valeur: state.co2Evite(_jours),
                    unite: 'kg',
                    decimales: 0,
                    couleur: AppColors.primary,
                  ),
                ),
              ],
            ),

            // ---------- Production vs consommation ----------
            const SectionHeader(
              titre: 'Production et consommation',
              sousTitre: 'Balayez le graphique pour changer de période',
            ),
            GestureDetector(
              onHorizontalDragEnd: _surBalayage,
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
                child: Column(
                  children: [
                    SizedBox(
                      height: 210,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: ProductionLineChart(key: ValueKey(_jours), jours: jours),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ChartLegend(couleur: AppColors.secondary, libelle: 'Production'),
                        SizedBox(width: 20),
                        ChartLegend(couleur: AppColors.consumption, libelle: 'Consommation', pointille: true),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ---------- Économies quotidiennes ----------
            SectionHeader(
              titre: 'Économies par jour',
              sousTitre: 'Tarif appliqué : ${Fmt.nombre(SolexInfo.tarifKwh, decimales: 3)} DT / kWh',
            ),
            AppCard(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
              child: SizedBox(
                height: 160,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: BarresChart(
                    key: ValueKey('barres$_jours'),
                    jours: jours,
                    valeur: (j) => j.economie(SolexInfo.tarifKwh),
                  ),
                ),
              ),
            ),

            // ---------- Meilleure journée ----------
            const SizedBox(height: 16),
            AppCard(
              color: AppColors.secondarySoft,
              ombre: false,
              child: Row(
                children: [
                  const Icon(Icons.emoji_events_outlined, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Meilleure journée : ${Fmt.dateLongue(meilleur.date)}',
                      style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ),
                  Text(
                    Fmt.kwh(meilleur.energieKwh),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Mis à jour à ${_miseAJour.hour.toString().padLeft(2, '0')}:${_miseAJour.minute.toString().padLeft(2, '0')} · tirez pour actualiser',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
