import 'package:share_plus/share_plus.dart';

/// Partage de contenu via la feuille de partage native (WhatsApp, e-mail, Messenger…).
class ShareService {
  static Future<void> partager(String texte, {String? sujet}) async {
    await SharePlus.instance.share(ShareParams(text: texte, subject: sujet));
  }
}
