import 'package:flutter/material.dart';

import '../models/composant.dart';
import '../services/launcher_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/page_transitions.dart';
import '../widgets/app_card.dart';
import '../widgets/composant_tile.dart';
import '../widgets/info_row.dart';
import '../widgets/section_header.dart';
import 'composant_detail_screen.dart';

/// Fiche de l'installation : visuel, caractéristiques et grille des équipements.
class InstallationScreen extends StatelessWidget {
  const InstallationScreen({super.key});

  void _basculerFavori(BuildContext context, Composant composant) {
    AppScope.read(context).basculerFavori(composant);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 1),
          content: Text(
            composant.favori
                ? '${composant.type.libelle} ajouté aux favoris'
                : '${composant.type.libelle} retiré des favoris',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final installation = state.installation;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon installation')),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ---------- Visuel principal (Stack : image + dégradé + textes) ----------
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    height: 190,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/panneau.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: AppColors.primary),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x10000000), Color(0xCC06372A)],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 14,
                          right: 14,
                          child: _Pastille(
                            icone: Icons.check_circle,
                            texte: 'Opérationnelle',
                          ),
                        ),
                        Positioned(
                          left: 18,
                          right: 18,
                          bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${Fmt.nombre(installation.puissanceKwc, decimales: 2)} kWc',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined, color: Colors.white70, size: 16),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      installation.adresse,
                                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ---------- Caractéristiques clés ----------
                Row(
                  children: [
                    _Caracteristique(
                      icone: Icons.solar_power_outlined,
                      valeur: '${installation.nombrePanneaux}',
                      libelle: 'Panneaux',
                    ),
                    const SizedBox(width: 10),
                    _Caracteristique(
                      icone: Icons.electrical_services_outlined,
                      valeur: installation.onduleur?.marque ?? '—',
                      libelle: 'Onduleur',
                    ),
                    const SizedBox(width: 10),
                    _Caracteristique(
                      icone: Icons.calendar_month_outlined,
                      valeur: '${installation.dateMiseEnService.year}',
                      libelle: 'Mise en service',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ---------- Fiche détaillée ----------
                AppCard(
                  child: Column(
                    children: [
                      InfoRow(icone: Icons.tag, libelle: 'Référence', valeur: installation.reference),
                      const Divider(),
                      InfoRow(
                        icone: Icons.power_outlined,
                        libelle: 'Raccordement',
                        valeur: installation.typeRaccordement,
                      ),
                      const Divider(),
                      InfoRow(
                        icone: Icons.event_outlined,
                        libelle: 'En service depuis',
                        valeur: Fmt.moisAnnee(installation.dateMiseEnService),
                      ),
                      const Divider(),
                      InfoRow(
                        icone: Icons.memory_outlined,
                        libelle: 'Onduleur',
                        valeur: installation.onduleur?.nomComplet ?? '—',
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => LauncherService.itineraire(
                          context,
                          installation.latitude,
                          installation.longitude,
                        ),
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('Voir sur la carte'),
                      ),
                    ],
                  ),
                ),

                SectionHeader(
                  titre: 'Équipements',
                  sousTitre: 'Appuyez pour le détail · double-appuyez pour un favori',
                ),
              ]),
            ),
          ),

          // ---------- Grille des équipements (GridView performante en sliver) ----------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverGrid.builder(
              itemCount: installation.composants.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.80,
              ),
              itemBuilder: (context, index) {
                final composant = installation.composants[index];
                return ComposantTile(
                  composant: composant,
                  onTap: () => Navigator.push(
                    context,
                    routeDouce<void>(ComposantDetailScreen(composant: composant)),
                  ),
                  onDoubleTap: () => _basculerFavori(context, composant),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Pastille extends StatelessWidget {
  final IconData icone;
  final String texte;
  const _Pastille({required this.icone, required this.texte});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 14, color: AppColors.success),
          const SizedBox(width: 4),
          Text(
            texte,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Caracteristique extends StatelessWidget {
  final IconData icone;
  final String valeur;
  final String libelle;

  const _Caracteristique({required this.icone, required this.valeur, required this.libelle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icone, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              valeur,
              style: theme.textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(libelle, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
