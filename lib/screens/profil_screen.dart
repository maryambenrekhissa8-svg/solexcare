import 'package:flutter/material.dart';

import '../data/solex_info.dart';
import '../services/intent_service.dart';
import '../services/launcher_service.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';

/// Profil client : informations, contact Solex, préférences et à propos.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Widget _logo({double taille = 44}) => Image.asset(
        'assets/images/logo_solex.png',
        width: taille,
        height: taille,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: taille,
          height: taille,
          color: AppColors.primary,
          child: Icon(Icons.wb_sunny_outlined, color: AppColors.secondary, size: taille * 0.6),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final installation = state.installation;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // ---------- Carte client ----------
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: ClipOval(child: _logo(taille: 60)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        installation.proprietaire,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Client ${SolexInfo.nom} depuis ${installation.dateMiseEnService.year}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${installation.reference} · ${Fmt.nombre(installation.puissanceKwc, decimales: 2)} kWc',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------- Contact Solex ----------
          const SectionHeader(titre: 'Contacter Solex', sousTitre: 'Une équipe locale à Sfax, à votre écoute'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.9,
            children: [
              _TuileContact(
                icone: Icons.call_outlined,
                titre: 'Appeler',
                detail: 'Service client',
                onTap: () => LauncherService.appeler(context),
              ),
              _TuileContact(
                icone: Icons.chat_outlined,
                titre: 'WhatsApp',
                detail: 'Réponse rapide',
                onTap: () => LauncherService.whatsapp(context, message: 'Bonjour Solex, '),
              ),
              _TuileContact(
                icone: Icons.mail_outline,
                titre: 'E-mail',
                detail: SolexInfo.email,
                onTap: () => LauncherService.email(context),
              ),
              _TuileContact(
                icone: Icons.directions_outlined,
                titre: 'Itinéraire',
                detail: SolexInfo.adresse,
                onTap: () => LauncherService.itineraire(context, SolexInfo.latitude, SolexInfo.longitude),
              ),
            ],
          ),

          // ---------- Préférences ----------
          const SectionHeader(titre: 'Préférences'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  value: state.notificationsPannes,
                  onChanged: state.setNotificationsPannes,
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Alertes de panne'),
                  subtitle: const Text('Être prévenu en cas d’anomalie'),
                ),
                const Divider(indent: 16, endIndent: 16),
                SwitchListTile(
                  value: state.rapportMensuel,
                  onChanged: state.setRapportMensuel,
                  secondary: const Icon(Icons.description_outlined),
                  title: const Text('Rapport mensuel'),
                  subtitle: const Text('Bilan de production chaque mois'),
                ),
              ],
            ),
          ),

          // ---------- Plus ----------
          const SectionHeader(titre: 'Plus'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Site web Solex'),
                  subtitle: const Text('Ouvrir avec Chrome, Edge…'),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => IntentService.ouvrirAvecChoix(context, SolexInfo.siteWeb),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: const Text("Partager l'application"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => ShareService.partager(
                    'Je suis ma production solaire avec SolexCare, l’application de ${SolexInfo.nom} ☀️',
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('À propos'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'SolexCare',
                    applicationVersion: '1.0.0',
                    applicationIcon: _logo(taille: 48),
                    children: [
                      const Text(
                        'Application de suivi et de maintenance des installations '
                        'photovoltaïques Solex PV.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('SolexCare v1.0 · ${SolexInfo.nom}, Sfax', style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _TuileContact extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String detail;
  final VoidCallback onTap;

  const _TuileContact({
    required this.icone,
    required this.titre,
    required this.detail,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.secondarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icone, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre, style: theme.textTheme.titleSmall),
                Text(
                  detail,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
