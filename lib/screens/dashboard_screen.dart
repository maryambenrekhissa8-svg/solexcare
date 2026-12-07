import 'package:flutter/material.dart';

import '../data/solex_info.dart';
import '../models/intervention.dart';
import '../services/launcher_service.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/page_transitions.dart';
import '../widgets/animated_value.dart';
import '../widgets/app_card.dart';
import '../widgets/energy_charts.dart';
import '../widgets/intervention_style.dart';
import '../widgets/quick_action.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import 'intervention_detail_screen.dart';
import 'rendez_vous_screen.dart';
import 'signalement_screen.dart';

/// Tableau de bord : vue d'ensemble de l'installation et de la production.
class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate; // permet d'ouvrir un autre onglet

  const DashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final maintenant = DateTime.now();
    final semaine = state.derniersJours(7);
    final rdv = state.prochainRendezVous;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // ---------------- En-tête ----------------
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Fmt.salutation(maintenant), style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 2),
                      Text(state.installation.proprietaire, style: theme.textTheme.headlineSmall),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Interventions en cours',
                  onPressed: () => onNavigate(3),
                  style: IconButton.styleFrom(backgroundColor: AppColors.surface),
                  icon: Badge(
                    isLabelVisible: state.interventionsActives.isNotEmpty,
                    backgroundColor: AppColors.secondary,
                    smallSize: 8,
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => onNavigate(4),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo_solex.png',
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.wb_sunny_outlined, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ---------------- Carte principale ----------------
            _CartePuissance(
              puissanceActuelle: state.puissanceInstantanee(maintenant),
              puissanceInstallee: state.installation.puissanceKwc,
              productionJour: state.aujourdHui.energieKwh,
              nbPanneaux: state.installation.nombrePanneaux,
              reference: state.installation.reference,
            ),

            // ---------------- Indicateurs ----------------
            const SectionHeader(titre: "Aperçu d'aujourd'hui"),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icone: Icons.wb_sunny_outlined,
                    libelle: 'Production',
                    valeur: state.aujourdHui.energieKwh,
                    unite: 'kWh',
                    couleur: AppColors.secondary,
                    tendance: state.tendanceProduction,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icone: Icons.home_outlined,
                    libelle: 'Consommation',
                    valeur: state.aujourdHui.consommationKwh,
                    unite: 'kWh',
                    couleur: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icone: Icons.savings_outlined,
                    libelle: 'Économies ce mois',
                    valeur: state.economiesDuMois,
                    unite: 'DT',
                    decimales: 3,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icone: Icons.pie_chart_outline,
                    libelle: 'Couverture solaire',
                    valeur: state.aujourdHui.couverture * 100,
                    unite: '%',
                    decimales: 0,
                    couleur: AppColors.info,
                  ),
                ),
              ],
            ),

            // ---------------- Graphique 7 jours ----------------
            SectionHeader(
              titre: 'Production des 7 derniers jours',
              sousTitre: 'Total : ${Fmt.kwh(state.productionTotale(7))}',
              action: 'Détails',
              onAction: () => onNavigate(2),
            ),
            AppCard(
              onTap: () => onNavigate(2),
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
              child: SizedBox(
                height: 150,
                child: BarresChart(jours: semaine, valeur: (j) => j.energieKwh),
              ),
            ),

            // ---------------- Raccourcis ----------------
            const SectionHeader(titre: 'Actions rapides'),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: QuickAction(
                      icone: Icons.report_problem_outlined,
                      libelle: 'Signaler',
                      couleur: AppColors.danger,
                      onTap: () => SignalementScreen.ouvrir(context),
                    ),
                  ),
                  Expanded(
                    child: QuickAction(
                      icone: Icons.event_available_outlined,
                      libelle: 'Rendez-vous',
                      onTap: () => RendezVousScreen.ouvrir(context),
                    ),
                  ),
                  Expanded(
                    child: QuickAction(
                      icone: Icons.call_outlined,
                      libelle: 'Appeler',
                      couleur: AppColors.secondary,
                      onTap: () => LauncherService.appeler(context),
                    ),
                  ),
                  Expanded(
                    child: QuickAction(
                      icone: Icons.ios_share,
                      libelle: 'Rapport',
                      couleur: AppColors.info,
                      onTap: () => ShareService.partager(
                        state.rapportProduction(7),
                        sujet: 'Rapport SolexCare',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---------------- Prochain rendez-vous ----------------
            const SectionHeader(titre: 'Prochain rendez-vous'),
            if (rdv != null)
              _CarteRendezVous(intervention: rdv)
            else
              AppCard(
                onTap: () => RendezVousScreen.ouvrir(context),
                child: Row(
                  children: [
                    const Icon(Icons.event_outlined, color: AppColors.textSecondary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Aucun rendez-vous prévu', style: theme.textTheme.bodyMedium),
                    ),
                    const Text(
                      'Planifier',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),

            // ---------------- Impact environnemental ----------------
            const SizedBox(height: 16),
            _CarteImpact(co2Kg: state.co2Evite(30)),
          ],
        ),
      ),
    );
  }
}

/// Grande carte verte : puissance actuelle et chiffres clés (Stack + dégradé).
class _CartePuissance extends StatelessWidget {
  final double puissanceActuelle;
  final double puissanceInstallee;
  final double productionJour;
  final int nbPanneaux;
  final String reference;

  const _CartePuissance({
    required this.puissanceActuelle,
    required this.puissanceInstallee,
    required this.productionJour,
    required this.nbPanneaux,
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    final enProduction = puissanceActuelle > 0.05;
    final ratio = (puissanceActuelle / puissanceInstallee).clamp(0.0, 1.0).toDouble();

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: Stack(
          children: [
            // Cercles décoratifs discrets
            Positioned(right: -40, top: -40, child: _Cercle(taille: 160)),
            Positioned(right: 40, bottom: -60, child: _Cercle(taille: 120)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _PastilleEtat(enProduction: enProduction),
                      const Spacer(),
                      Text(reference, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text('Puissance actuelle', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      AnimatedValue(
                        valeur: puissanceActuelle,
                        decimales: 2,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('kW', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: ratio),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.15),
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _ChiffreCle(libelle: 'Installée', valeur: '${Fmt.nombre(puissanceInstallee, decimales: 2)} kWc'),
                      _ChiffreCle(libelle: "Aujourd'hui", valeur: Fmt.kwh(productionJour)),
                      _ChiffreCle(libelle: 'Panneaux', valeur: '$nbPanneaux'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cercle extends StatelessWidget {
  final double taille;
  const _Cercle({required this.taille});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.05),
      ),
    );
  }
}

class _PastilleEtat extends StatelessWidget {
  final bool enProduction;
  const _PastilleEtat({required this.enProduction});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: enProduction ? AppColors.secondary : Colors.white54,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            enProduction ? 'En production' : 'En veille (nuit)',
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ChiffreCle extends StatelessWidget {
  final String libelle;
  final String valeur;
  const _ChiffreCle({required this.libelle, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(libelle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 2),
          Text(
            valeur,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Carte du prochain rendez-vous (ouvre le détail).
class _CarteRendezVous extends StatelessWidget {
  final Intervention intervention;
  const _CarteRendezVous({required this.intervention});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = intervention.dateRdv!;
    return AppCard(
      onTap: () => Navigator.push(
        context,
        routeDouce<void>(InterventionDetailScreen(intervention: intervention)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.secondarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(
                  Fmt.jourCourt(date),
                  style: const TextStyle(fontSize: 12, color: AppColors.primary),
                ),
                Text(
                  '${date.day}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(intervention.type.libelle, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(intervention.creneau ?? 'Créneau à confirmer', style: theme.textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(intervention.technicien ?? SolexInfo.nom, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            InterventionStyle.iconeStatut(intervention.statut),
            color: InterventionStyle.couleurStatut(intervention.statut),
          ),
        ],
      ),
    );
  }
}

/// Carte « impact environnemental » (fond vert clair).
class _CarteImpact extends StatelessWidget {
  final double co2Kg;
  const _CarteImpact({required this.co2Kg});

  @override
  Widget build(BuildContext context) {
    final arbres = (co2Kg / 25).round(); // ≈ 25 kg de CO₂ absorbés par arbre et par an
    return AppCard(
      color: AppColors.secondarySoft,
      ombre: false,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.eco_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${Fmt.nombre(co2Kg, decimales: 0)} kg de CO₂ évités',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Sur 30 jours, soit l\'équivalent de $arbres arbres plantés 🌱',
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
