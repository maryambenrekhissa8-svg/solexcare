import 'package:flutter/material.dart';

import '../models/intervention.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/page_transitions.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/intervention_card.dart';
import 'intervention_detail_screen.dart';
import 'rendez_vous_screen.dart';
import 'signalement_screen.dart';

/// Suivi des interventions : filtres, historique, gestes (appui long, balayage).
class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  static const List<String> _filtres = ['Toutes', 'En cours', 'Terminées', 'Annulées'];
  int _filtre = 0;

  List<Intervention> _appliquerFiltre(List<Intervention> liste) => switch (_filtre) {
        1 => liste.where((i) => i.statut.estActive).toList(),
        2 => liste.where((i) => i.statut == StatutIntervention.terminee).toList(),
        3 => liste.where((i) => i.statut == StatutIntervention.annulee).toList(),
        _ => liste,
      };

  void _ouvrirDetail(Intervention intervention) {
    Navigator.push(context, routeDouce<void>(InterventionDetailScreen(intervention: intervention)));
  }

  /// Balayage : archive l'intervention, avec possibilité d'annuler.
  void _archiver(Intervention intervention) {
    final state = AppScope.read(context);
    final position = state.archiverIntervention(intervention);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${intervention.id} archivée'),
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => state.restaurerIntervention(intervention, position),
          ),
        ),
      );
  }

  /// Appui prolongé : menu d'actions rapides.
  void _afficherActions(Intervention intervention) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (feuille) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                '${intervention.id} · ${intervention.type.libelle}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('Voir le détail'),
              onTap: () {
                Navigator.pop(feuille);
                _ouvrirDetail(intervention);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('Partager'),
              onTap: () {
                Navigator.pop(feuille);
                ShareService.partager(
                  'Intervention ${intervention.id} – ${intervention.type.libelle}\n'
                  'Statut : ${intervention.statut.libelle}\n'
                  'Demandée le ${Fmt.date(intervention.dateDemande)}',
                );
              },
            ),
            if (intervention.statut.estActive)
              ListTile(
                leading: const Icon(Icons.cancel_outlined, color: AppColors.danger),
                title: const Text('Annuler la demande', style: TextStyle(color: AppColors.danger)),
                onTap: () {
                  Navigator.pop(feuille);
                  AppScope.read(context).annulerIntervention(intervention.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${intervention.id} annulée')),
                  );
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final toutes = state.interventions;
    final liste = _appliquerFiltre(toutes);
    final rdv = state.prochainRendezVous;
    final nbActives = toutes.where((i) => i.statut.estActive).length;
    final nbTerminees = toutes.where((i) => i.statut == StatutIntervention.terminee).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance'),
        actions: [
          IconButton(
            tooltip: 'Prendre rendez-vous',
            onPressed: () => RendezVousScreen.ouvrir(context),
            icon: const Icon(Icons.edit_calendar_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => SignalementScreen.ouvrir(context),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle demande'),
      ),
      // ListView.builder : seul ce qui est visible est construit (performant).
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        itemCount: liste.isEmpty ? 2 : liste.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _EnTete(
              nbActives: nbActives,
              nbTerminees: nbTerminees,
              total: toutes.length,
              rdv: rdv,
              filtres: _filtres,
              filtre: _filtre,
              onFiltre: (i) => setState(() => _filtre = i),
              onRdv: rdv == null ? null : () => _ouvrirDetail(rdv),
            );
          }
          if (liste.isEmpty) {
            return const EmptyState(
              icone: Icons.inbox_outlined,
              titre: 'Aucune intervention',
              message: 'Aucune intervention ne correspond à ce filtre.',
            );
          }

          final intervention = liste[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Dismissible(
              key: ValueKey(intervention.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => _archiver(intervention),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Archiver', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    SizedBox(width: 8),
                    Icon(Icons.archive_outlined, color: Colors.white),
                  ],
                ),
              ),
              child: InterventionCard(
                intervention: intervention,
                onTap: () => _ouvrirDetail(intervention),
                onLongPress: () => _afficherActions(intervention),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Haut de liste : compteurs, prochain rendez-vous et filtres.
class _EnTete extends StatelessWidget {
  final int nbActives;
  final int nbTerminees;
  final int total;
  final Intervention? rdv;
  final List<String> filtres;
  final int filtre;
  final ValueChanged<int> onFiltre;
  final VoidCallback? onRdv;

  const _EnTete({
    required this.nbActives,
    required this.nbTerminees,
    required this.total,
    required this.rdv,
    required this.filtres,
    required this.filtre,
    required this.onFiltre,
    required this.onRdv,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Compteur(valeur: nbActives, libelle: 'En cours', couleur: AppColors.warning),
            const SizedBox(width: 10),
            _Compteur(valeur: nbTerminees, libelle: 'Terminées', couleur: AppColors.success),
            const SizedBox(width: 10),
            _Compteur(valeur: total, libelle: 'Total', couleur: AppColors.primary),
          ],
        ),
        if (rdv != null) ...[
          const SizedBox(height: 14),
          AppCard(
            color: AppColors.primary,
            ombre: false,
            onTap: onRdv,
            child: Row(
              children: [
                const Icon(Icons.event_available_outlined, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Prochain rendez-vous', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 2),
                      Text(
                        '${Fmt.dateLongue(rdv!.dateRdv!)} · ${rdv!.creneau ?? ''}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < filtres.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filtres[i]),
                    selected: filtre == i,
                    onSelected: (_) => onFiltre(i),
                    showCheckmark: false,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: filtre == i ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Astuce : appui long pour plus d’options · balayez vers la gauche pour archiver',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _Compteur extends StatelessWidget {
  final int valeur;
  final String libelle;
  final Color couleur;

  const _Compteur({required this.valeur, required this.libelle, required this.couleur});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$valeur',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: couleur),
            ),
            const SizedBox(height: 2),
            Text(libelle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
