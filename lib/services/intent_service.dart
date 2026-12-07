import 'dart:io' show Platform;

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ouvre un lien en laissant l'utilisateur choisir l'application
/// (Chrome, Edge, Firefox…) grâce à un Intent Android ACTION_VIEW
/// affiché dans un sélecteur « Ouvrir avec ».
class IntentService {
  static Future<void> ouvrirAvecChoix(
    BuildContext context,
    String url, {
    String titre = 'Ouvrir avec',
  }) async {
    final messenger = ScaffoldMessenger.of(context); // récupéré avant l'attente
    try {
      if (Platform.isAndroid) {
        final intent = AndroidIntent(action: 'action_view', data: url);
        await intent.launchChooser(titre); // affiche la liste des navigateurs
      } else {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Impossible d'ouvrir le lien sur cet appareil.")),
      );
    }
  }
}
