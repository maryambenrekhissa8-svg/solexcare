import 'package:flutter/material.dart';

import '../models/composant.dart';
import '../services/intent_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/composant_tile.dart';
import '../widgets/info_row.dart';
import '../widgets/section_header.dart';
import 'signalement_screen.dart';

/// Détail d'un équipement. Reçoit l'objet Composant en argument de constructeur.
class ComposantDetailScreen extends StatelessWidget {
  final Composant composant;

  const ComposantDetailScreen({super.key, required this.composant});

  String _conseil(TypeComposant type) => switch (type) {
        TypeComposant.panneau =>
          'Un nettoyage tous les 3 à 6 mois limite les pertes dues à la poussière et au sable.',
        TypeComposant.onduleur =>
          "Gardez l'onduleur dans un endroit ventilé et signalez tout code d'erreur affiché.",
        TypeComposant.structure =>
          'Une inspection annuelle des fixations est recommandée, surtout après un vent fort.',
        TypeComposant.protection =>
          'Ne réarmez jamais un disjoncteur plusieurs fois de suite : contactez un technicien.',
        TypeComposant.compteur =>
          "Le compteur bidirectionnel mesure l'énergie injectée sur le réseau STEG.",
      };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context); // reconstruit l'écran si le favori change
    final theme = Theme.of(context);
    final miseEnService = state.installation.dateMiseEnService;

    final dureeTotale = composant.finGarantie.difference(miseEnService).inDays;
    final ecoule = DateTime.now().difference(miseEnService).inDays;
    final progression =
        dureeTotale <= 0 ? 1.0 : (ecoule / dureeTotale).clamp(0.0, 1.0).toDouble();
    final sousGarantie = composant.sousGarantie;
    final couleurGarantie = sousGarantie ? AppColors.success : AppColors.danger;

    return Scaffold(
      appBar: AppBar(
        title: Text(composant.type.libelle),
        actions: [
          IconButton(
            tooltip: 'Favori',
            onPressed: () => state.basculerFavori(composant),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: Icon(
                composant.favori ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(composant.favori),
                color: composant.favori ? AppColors.secondary : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // ---------- Visuel (animation Hero depuis la grille) ----------
          Hero(
            tag: 'composant-${composant.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 200,
                child: composant.image == null
                    ? _FondIcone(type: composant.type)
                    : Image.asset(
                        composant.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _FondIcone(type: composant.type),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(composant.nomComplet, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Quantité installée : ${composant.quantite}', style: theme.textTheme.bodyMedium),

          // ---------- Garantie ----------
          const SectionHeader(titre: 'Garantie'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      sousGarantie ? Icons.verified_outlined : Icons.error_outline,
                      color: couleurGarantie,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        sousGarantie ? 'Sous garantie' : 'Garantie expirée',
                        style: theme.textTheme.titleSmall?.copyWith(color: couleurGarantie),
                      ),
                    ),
                    Text(Fmt.date(composant.finGarantie), style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progression,
                    minHeight: 8,
                    backgroundColor: AppColors.surface,
                    color: couleurGarantie,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${Fmt.nombre(progression * 100, decimales: 0)} % de la période de garantie écoulée',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),

          // ---------- Caractéristiques ----------
          const SectionHeader(titre: 'Caractéristiques'),
          AppCard(
            child: Column(
              children: [
                InfoRow(icone: Icons.category_outlined, libelle: 'Type', valeur: composant.type.libelle),
                const Divider(),
                InfoRow(icone: Icons.business_outlined, libelle: 'Marque', valeur: composant.marque),
                const Divider(),
                InfoRow(icone: Icons.memory_outlined, libelle: 'Modèle', valeur: composant.modele),
                const Divider(),
                InfoRow(
                  icone: Icons.event_outlined,
                  libelle: 'Installé le',
                  valeur: Fmt.date(miseEnService),
                ),
              ],
            ),
          ),

          // ---------- Conseil ----------
          const SizedBox(height: 16),
          AppCard(
            color: AppColors.secondarySoft,
            ombre: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _conseil(composant.type),
                    style: const TextStyle(color: AppColors.textPrimary, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (composant.lienFabricant != null) ...[
            OutlinedButton.icon(
              onPressed: () => IntentService.ouvrirAvecChoix(context, composant.lienFabricant!),
              icon: const Icon(Icons.open_in_browser),
              label: const Text('Site du fabricant'),
            ),
            const SizedBox(height: 10),
          ],
          ElevatedButton.icon(
            onPressed: () => SignalementScreen.ouvrir(context, composant: composant),
            icon: const Icon(Icons.report_problem_outlined),
            label: const Text('Signaler un problème sur cet équipement'),
          ),
        ],
      ),
    );
  }
}

class _FondIcone extends StatelessWidget {
  final TypeComposant type;
  const _FondIcone({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: Center(child: Icon(iconeComposant(type), size: 72, color: AppColors.primary)),
    );
  }
}
