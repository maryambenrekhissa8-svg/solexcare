import 'package:flutter/material.dart';

import '../models/intervention.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/page_transitions.dart';
import '../widgets/app_card.dart';
import '../widgets/intervention_style.dart';
import '../widgets/section_header.dart';

/// Prise de rendez-vous avec un technicien.
/// Renvoie une Intervention « planifiée » avec Navigator.pop(context, intervention).
class RendezVousScreen extends StatefulWidget {
  const RendezVousScreen({super.key});

  static Future<void> ouvrir(BuildContext context) async {
    final resultat = await Navigator.push<Intervention>(
      context,
      routeDouce<Intervention>(const RendezVousScreen()),
    );
    if (resultat == null || !context.mounted) return;
    AppScope.read(context).ajouterIntervention(resultat);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rendez-vous confirmé : ${Fmt.dateLongue(resultat.dateRdv!)} ✓'),
      ),
    );
  }

  @override
  State<RendezVousScreen> createState() => _RendezVousScreenState();
}

class _RendezVousScreenState extends State<RendezVousScreen> {
  static const List<String> _creneaux = ['Matin · 8h – 12h', 'Après-midi · 14h – 17h'];

  final _noteController = TextEditingController();
  late final List<DateTime> _joursDisponibles = _calculerJours();

  TypeIntervention _motif = TypeIntervention.maintenancePreventive;
  DateTime? _date;
  String? _creneau;
  bool _rappel = true;

  /// 12 prochains jours ouvrés (dimanche exclu).
  List<DateTime> _calculerJours() {
    final aujourdHui = DateTime.now();
    final jours = <DateTime>[];
    var d = DateTime(aujourdHui.year, aujourdHui.month, aujourdHui.day);
    while (jours.length < 12) {
      d = d.add(const Duration(days: 1));
      if (d.weekday != DateTime.sunday) jours.add(d);
    }
    return jours;
  }

  bool get _complet => _date != null && _creneau != null;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _confirmer() {
    final state = AppScope.read(context);
    final note = _noteController.text.trim();
    final intervention = Intervention(
      id: state.nouvelIdentifiant(),
      type: _motif,
      description: note.isEmpty ? _motif.libelle : note,
      urgence: Urgence.faible,
      statut: StatutIntervention.planifiee,
      dateDemande: DateTime.now(),
      dateRdv: _date,
      creneau: _creneau,
      technicien: 'Équipe technique Solex',
    );
    Navigator.pop(context, intervention);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Prendre rendez-vous')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            "Choisissez le motif, la date et le créneau : l'équipe Solex confirme votre visite.",
            style: theme.textTheme.bodyMedium,
          ),

          // ---------- Motif (RadioButton) ----------
          const SectionHeader(titre: 'Motif de la visite'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: RadioGroup<TypeIntervention>(
              groupValue: _motif,
              onChanged: (valeur) {
                if (valeur != null) setState(() => _motif = valeur);
              },
              child: Column(
                children: [
                  for (final motif in TypeIntervention.motifsRendezVous)
                    RadioListTile<TypeIntervention>(
                      value: motif,
                      title: Text(motif.libelle),
                      secondary: Icon(
                        InterventionStyle.iconeType(motif),
                        color: _motif == motif ? AppColors.primary : AppColors.textSecondary,
                      ),
                      controlAffinity: ListTileControlAffinity.trailing,
                      activeColor: AppColors.primary,
                    ),
                ],
              ),
            ),
          ),

          // ---------- Date (liste horizontale de jours) ----------
          const SectionHeader(titre: 'Date', sousTitre: 'Du lundi au samedi'),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _joursDisponibles.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final jour = _joursDisponibles[index];
                final actif = _date == jour;
                return InkWell(
                  onTap: () => setState(() => _date = jour),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 62,
                    decoration: BoxDecoration(
                      color: actif ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          Fmt.jourCourt(jour),
                          style: TextStyle(
                            fontSize: 12,
                            color: actif ? Colors.white70 : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${jour.day}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: actif ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ---------- Créneau ----------
          const SectionHeader(titre: 'Créneau'),
          Row(
            children: [
              for (final c in _creneaux)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: c == _creneaux.last ? 0 : 10),
                    child: _ChoixCreneau(
                      libelle: c,
                      icone: c == _creneaux.first ? Icons.wb_twilight : Icons.wb_sunny_outlined,
                      selectionne: _creneau == c,
                      onTap: () => setState(() => _creneau = c),
                    ),
                  ),
                ),
            ],
          ),

          // ---------- Note (TextField) ----------
          const SectionHeader(titre: 'Précisions (optionnel)'),
          TextField(
            controller: _noteController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: AppInputs.decoration(
              label: 'Informations pour le technicien',
              hint: "Ex. : accès au toit par l'escalier extérieur",
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: CheckboxListTile(
              value: _rappel,
              onChanged: (v) => setState(() => _rappel = v ?? false),
              title: const Text('Me rappeler la veille du rendez-vous'),
              secondary: const Icon(Icons.notifications_active_outlined),
              activeColor: AppColors.primary,
            ),
          ),

          // ---------- Récapitulatif animé ----------
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: _complet
                ? Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: AppCard(
                      color: AppColors.secondarySoft,
                      ombre: false,
                      child: Row(
                        children: [
                          const Icon(Icons.event_available_outlined, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${_motif.libelle}\n${Fmt.dateLongue(_date!)} · $_creneau',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: 24),

          // ---------- Boutons ----------
          ElevatedButton(
            onPressed: _complet ? _confirmer : null,
            child: Text(_complet ? 'Confirmer le rendez-vous' : 'Choisissez une date et un créneau'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }
}

class _ChoixCreneau extends StatelessWidget {
  final String libelle;
  final IconData icone;
  final bool selectionne;
  final VoidCallback onTap;

  const _ChoixCreneau({
    required this.libelle,
    required this.icone,
    required this.selectionne,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: selectionne ? AppColors.secondarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selectionne ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icone, color: selectionne ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(height: 8),
            Text(
              libelle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selectionne ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
