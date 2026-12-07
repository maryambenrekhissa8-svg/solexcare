import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/solex_info.dart';

/// Ouverture d'applications externes : téléphone, WhatsApp, e-mail, Google Maps.
class LauncherService {
  static Future<void> _ouvrir(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context); // récupéré avant l'attente
    bool ouvert;
    try {
      ouvert = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ouvert = false;
    }
    if (!ouvert) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Aucune application disponible pour cette action.")),
      );
    }
  }

  static Future<void> appeler(BuildContext context, [String numero = SolexInfo.telephone]) =>
      _ouvrir(context, Uri(scheme: 'tel', path: numero));

  static Future<void> whatsapp(BuildContext context, {String message = ''}) => _ouvrir(
        context,
        Uri.parse('https://wa.me/${SolexInfo.whatsapp}?text=${Uri.encodeComponent(message)}'),
      );

  static Future<void> email(BuildContext context, {String sujet = 'Demande SolexCare'}) => _ouvrir(
        context,
        Uri(
          scheme: 'mailto',
          path: SolexInfo.email,
          query: 'subject=${Uri.encodeComponent(sujet)}',
        ),
      );

  static Future<void> itineraire(BuildContext context, double latitude, double longitude) => _ouvrir(
        context,
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'),
      );
}
