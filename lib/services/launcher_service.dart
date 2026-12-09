import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/club.dart';
import '../models/event.dart';
import '../utils/format.dart';

/// Wrappers around platform services (url_launcher, share_plus).
/// Each launcher returns false when no app can handle the link.
class LauncherService {
  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openUrl(String url) => _launch(Uri.parse(url));

  static Future<bool> email(String to, {String? subject}) => _launch(Uri(
        scheme: 'mailto',
        path: to,
        query: subject == null ? null : 'subject=${Uri.encodeComponent(subject)}',
      ));

  static Future<bool> call(String phone) =>
      _launch(Uri(scheme: 'tel', path: phone.replaceAll(' ', '')));

  static Future<bool> openMaps(String query) => _launch(
      Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query}));

  static Future<void> shareEvent(Event event, Club club) => SharePlus.instance.share(
        ShareParams(
          subject: event.title,
          text: '${event.title} — ${club.shortName}\n'
              '${formatDateTime(event.dateTime)}\n'
              '${event.isOnline ? 'En ligne' : event.venueName}\n\n'
              'Découvert sur Agora, la vie associative de l\'ESCS.',
        ),
      );
}
