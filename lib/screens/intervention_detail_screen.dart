import 'package:flutter/material.dart';

import '../models/intervention.dart';
import '../services/launcher_service.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/info_row.dart';
import '../widgets/intervention_style.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Détail d'une intervention. Reçoit l'objet Intervention en argument de constructeur.
class InterventionDetailScreen extends StatelessWidget {
  final Intervention intervention;

  const InterventionDetailScreen({super.key, required this.intervention});

  Future<void> _confirmerAnnulation(BuildContext context, Intervention courante) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (dialogue) => AlertDialog(
        title: const Text('Annuler la demande ?'),
        content: Text('La demande ${courante.id} sera annulée. Cette action est définitive.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogue, false), child: const Text('Retour')),
          TextButton(
            onPressed: () => Navigator.pop(dialogue, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Annuler la demande'),
          ),
        ],
      ),
    );
    if (confirme != true || !context.mounted) return;
    AppScope.read(context).annulerIntervention(courante.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Demande ${courante.id} annulée')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Version à jour depuis l'état global (le statut peut changer, ex. annulation)
    final courante = AppScope.of(context).parId(intervention.id) ?? intervention;
    final theme = Theme.of(context);
    final couleur = InterventionStyle.couleurStatut(courante.statut);
    final ligneDate = courante.dateRdv != null
        ? 'Rendez-vous : ${Fmt.dateLongue(courante.dateRdv!)} (${courante.creneau ?? 'créneau à confirmer'})'
        : 'Demandée le ${Fmt.date(courante.dateDemande)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(courante.id),
        actions: [
          IconButton(
            tooltip: 'Partager',
            onPressed: () => ShareService.partager(
              'Intervention ${courante.id} – ${courante.type.libelle}\n'
              'Statut : ${courante.statut.libelle}\n'
              '$ligneDate',
            ),
            icon: const Icon(Icons.share_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // ---------- En-tête ----------
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: couleur.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(InterventionStyle.iconeType(courante.type), color: couleur, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(courante.type.libelle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text('Demandée le ${Fmt.date(courante.dateDemande)}', style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      StatusBadge(statut: courante.statut),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------- Suivi ----------
          const SectionHeader(titre: 'Suivi de la demande'),
          if (courante.statut == StatutIntervention.annulee)
            AppCard(
              color: AppColors.danger.withValues(alpha: 0.08),
              ombre: false,
              child: const Row(
                children: [
                  Icon(Icons.cancel_outlined, color: AppColors.danger),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Cette demande a été annulée.',
                      style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            )
          else
            AppCard(child: _Chronologie(etapeActuelle: courante.statut.etape)),

          // ---------- Rendez-vous ----------
          if (courante.dateRdv != null) ...[
            const SectionHeader(titre: 'Rendez-vous'),
            AppCard(
              child: Column(
                children: [
                  InfoRow(
                    icone: Icons.event_outlined,
                    libelle: 'Date',
                    valeur: Fmt.dateLongue(courante.dateRdv!),
                  ),
                  const Divider(),
                  InfoRow(
                    icone: Icons.schedule,
                    libelle: 'Créneau',
                    valeur: courante.creneau ?? 'À confirmer',
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.secondarySoft,
                          child: Icon(Icons.engineering_outlined, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(courante.technicien ?? 'Technicien Solex', style: theme.textTheme.titleSmall),
                              Text('Intervenant', style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Appeler',
                          onPressed: () => LauncherService.appeler(context),
                          icon: const Icon(Icons.call_outlined),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ---------- Détails ----------
          const SectionHeader(titre: 'Détails'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  icone: Icons.priority_high_rounded,
                  libelle: 'Urgence',
                  valeur: courante.urgence.libelle,
                ),
                if (courante.equipement != null) ...[
                  const Divider(),
                  InfoRow(
                    icone: Icons.memory_outlined,
                    libelle: 'Équipement',
                    valeur: courante.equipement!,
                  ),
                ],
                const Divider(),
                InfoRow(
                  icone: Icons.weekend_outlined,
                  libelle: 'Disponible le week-end',
                  valeur: courante.disponibleWeekend ? 'Oui' : 'Non',
                ),
                const Divider(),
                const SizedBox(height: 10),
                Text('Description', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(courante.description, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---------- Actions ----------
          ElevatedButton.icon(
            onPressed: () => LauncherService.whatsapp(
              context,
              message: 'Bonjour Solex, je vous contacte au sujet de ma demande ${courante.id}.',
            ),
            icon: const Icon(Icons.chat_outlined),
            label: const Text('Contacter Solex sur WhatsApp'),
          ),
          if (courante.statut.estActive) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _confirmerAnnulation(context, courante),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: BorderSide(color: AppColors.danger.withValues(alpha: 0.4)),
              ),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Annuler la demande'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Frise de suivi : En attente → Planifiée → En cours → Terminée.
class _Chronologie extends StatelessWidget {
  final int etapeActuelle;
  const _Chronologie({required this.etapeActuelle});

  static const List<String> _etapes = [
    'Demande reçue',
    'Intervention planifiée',
    'Technicien sur place',
    'Intervention terminée',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (var i = 0; i < _etapes.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= etapeActuelle ? AppColors.success : AppColors.surface,
                      border: Border.all(
                        color: i <= etapeActuelle ? AppColors.success : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: i <= etapeActuelle
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                  if (i < _etapes.length - 1)
                    Container(
                      width: 2,
                      height: 28,
                      color: i < etapeActuelle ? AppColors.success : AppColors.border,
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    _etapes[i],
                    style: i <= etapeActuelle
                        ? theme.textTheme.titleSmall
                        : theme.textTheme.bodyMedium,
                  ),
                ),
              ),
              if (i == etapeActuelle)
                const Text(
                  'Étape actuelle',
                  style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w600),
                ),
            ],
          ),
      ],
    );
  }
}
