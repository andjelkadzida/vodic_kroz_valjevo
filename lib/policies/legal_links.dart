import 'package:url_launcher/url_launcher_string.dart';

const _legalSite = 'https://andjelkadzida.github.io/vodic_kroz_valjevo/';

Future<void> openTermsOfUse() => _openLegalPage(_legalSite);

Future<void> openPrivacyPolicy() => _openLegalPage('${_legalSite}privacy');

Future<void> _openLegalPage(String url) async {
  if (!await launchUrlString(url, mode: LaunchMode.externalApplication)) {
    throw StateError('Could not open legal page: $url');
  }
}
