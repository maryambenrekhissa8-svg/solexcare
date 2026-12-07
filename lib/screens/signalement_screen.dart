import 'package:flutter/material.dart';

import '../models/composant.dart';
import '../models/intervention.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/page_transitions.dart';
import '../widgets/app_card.dart';
import '../widgets/intervention_style.dart';
import '../widgets/section_header.dart';

/// Formulaire de signalement de panne.
/// Renvoie l'Intervention créée à l'écran précédent avec Navigator.pop(context, intervention).
class SignalementScreen extends StatefulWidget {
  final Composant? composant; // équipement concerné (optionnel)

  const SignalementScreen({super.key, this.composant});

  /// Ouvre le formulaire, attend le résultat, puis l'ajoute à l'état global.
  static Future<void> ouvrir(BuildContext context, {Composant? composant}) async {
    final resultat = await Navigator.push<Intervention>(
      context,
      routeDouce<Intervention>(SignalementScreen(composant: composant)),
    );
    if (resultat == null || !context.mounted) return; // formulaire annulé
    AppScope.read(context).ajouterIntervention(resultat);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Demande ${resultat.id} envoyée à Solex ✓')),
    );
  }

  @override
  State<SignalementScreen> createState() => _SignalementScreenState();
}

class _SignalementScreenState extends State<SignalementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  TypeIntervention? _type;
  Urgence _urgence = Urgence.moyenne;
  bool _disponibleWeekend = false;
  bool _accepteAppel = true;
  bool _typeManquant = false;
  bool _envoiEnCours = false;

  @override
  void initState() {
    super.initState();
    // Pré-sélection selon l'équipement reçu en argument
    _type = switch (widget.composant?.type) {
      TypeComposant.onduleur => TypeIntervention.onduleur,
      TypeComposant.panneau => TypeIntervention.panneaux,
      _ => null,
    };
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    final formulaireValide = _formKey.currentState!.validate();
    setState(() => _typeManquant = _type == null);
    if (!formulaireValide || _type == null) return;

    setState(() => _envoiEnCours = true);
    await Future<void>.delayed(const Duration(milliseconds: 700)); // simulation d'envoi
    if (!mounted) return;

    final state = AppScope.read(context);
    final intervention = Intervention(
      id: state.nouvelIdentifiant(),
      type: _type!,
      description: _descriptionController.text.trim(),
      urgence: _urgence,
      statut: StatutIntervention.enAttente,
      dateDemande: DateTime.now(),
      equipement: widget.composant?.nomComplet,
      disponibleWeekend: _disponibleWeekend,
    );
    Navigator.pop(context, intervention); // renvoie le résultat
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Signaler une panne')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
              'Décrivez le problème : un technicien Solex vous recontacte rapidement.',
              style: theme.textTheme.bodyMedium,
            ),
            if (widget.composant != null) ...[
              const SizedBox(height: 16),
              AppCard(
                color: AppColors.secondarySoft,
                ombre: false,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.link, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Équipement : ${widget.composant!.nomComplet}',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ---------- Type de problème (RadioButton) ----------
            SectionHeader(
              titre: 'Type de problème',
              sousTitre: _typeManquant ? 'Veuillez choisir un type' : null,
            ),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: RadioGroup<TypeIntervention>(
                groupValue: _type,
                onChanged: (valeur) => setState(() {
                  _type = valeur;
                  _typeManquant = false;
                }),
                child: Column(
                  children: [
                    for (final type in TypeIntervention.pannes)
                      RadioListTile<TypeIntervention>(
                        value: type,
                        title: Text(type.libelle, style: theme.textTheme.bodyLarge),
                        secondary: Icon(
                          InterventionStyle.iconeType(type),
                          color: _type == type ? AppColors.primary : AppColors.textSecondary,
                        ),
                        controlAffinity: ListTileControlAffinity.trailing,
                        activeColor: AppColors.primary,
                      ),
                  ],
                ),
              ),
            ),
            if (_typeManquant)
              const Padding(
                padding: EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  'Sélectionnez le type de problème.',
                  style: TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ),

            // ---------- Urgence ----------
            const SectionHeader(titre: "Niveau d'urgence"),
            Row(
              children: [
                for (final u in Urgence.values)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: u == Urgence.haute ? 0 : 8),
                      child: _ChoixUrgence(
                        urgence: u,
                        selectionne: _urgence == u,
                        onTap: () => setState(() => _urgence = u),
                      ),
                    ),
                  ),
              ],
            ),

            // ---------- Description (TextField) ----------
            const SectionHeader(titre: 'Description'),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              decoration: AppInputs.decoration(
                label: 'Que se passe-t-il ?',
                hint: "Ex. : l'onduleur affiche un voyant rouge depuis ce matin",
              ),
              validator: (texte) {
                if (texte == null || texte.trim().isEmpty) return 'La description est obligatoire.';
                if (texte.trim().length < 10) return 'Ajoutez quelques détails (10 caractères minimum).';
                return null;
              },
            ),

            // ---------- Disponibilités (Checkbox) ----------
            const SectionHeader(titre: 'Disponibilités'),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  CheckboxListTile(
                    value: _disponibleWeekend,
                    onChanged: (v) => setState(() => _disponibleWeekend = v ?? false),
                    title: const Text('Je suis disponible le week-end'),
                    secondary: const Icon(Icons.weekend_outlined),
                    activeColor: AppColors.primary,
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  CheckboxListTile(
                    value: _accepteAppel,
                    onChanged: (v) => setState(() => _accepteAppel = v ?? false),
                    title: const Text('Être rappelé par téléphone'),
                    secondary: const Icon(Icons.phone_callback_outlined),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ---------- Boutons d'action ----------
            ElevatedButton(
              onPressed: _envoiEnCours ? null : _envoyer,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _envoiEnCours
                    ? const SizedBox(
                        key: ValueKey('chargement'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
                      )
                    : const Text('Envoyer la demande', key: ValueKey('texte')),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _envoiEnCours ? null : () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte sélectionnable pour le niveau d'urgence.
class _ChoixUrgence extends StatelessWidget {
  final Urgence urgence;
  final bool selectionne;
  final VoidCallback onTap;

  const _ChoixUrgence({required this.urgence, required this.selectionne, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final couleur = InterventionStyle.couleurUrgence(urgence);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selectionne ? couleur.withValues(alpha: 0.12) : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selectionne ? couleur : Colors.transparent, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(Icons.circle, size: 10, color: couleur),
            const SizedBox(height: 6),
            Text(
              urgence.libelle,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selectionne ? couleur : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
