import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ouverture de liens externes avec le package url_launcher :
/// navigateur (GitHub, LinkedIn, CV), application mail, téléphone.
class LinkService {
  static Future<void> openWeb(BuildContext context, String url) {
    final fixed = url.startsWith('http') ? url : 'https://$url';
    return _launch(context, Uri.parse(fixed));
  }

  static Future<void> email(BuildContext context, String address) {
    return _launch(context, Uri(scheme: 'mailto', path: address));
  }

  static Future<void> call(BuildContext context, String phone) {
    return _launch(context, Uri(scheme: 'tel', path: phone.replaceAll(' ', '')));
  }

  static Future<void> _launch(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    bool ok = false;
    try {
      // externalApplication : ouvre l'application adaptée (navigateur, mail...).
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text('Impossible d\'ouvrir $uri')),
      );
    }
  }
}
