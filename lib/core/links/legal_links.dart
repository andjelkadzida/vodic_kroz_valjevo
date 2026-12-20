import 'package:url_launcher/url_launcher_string.dart';

const _legalSite = 'https://andjelkadzida.github.io/vodic_kroz_valjevo/';

const termsOfUseUrl = _legalSite;

const privacyPolicyUrl = '${_legalSite}privacy';

/// Opens a legal page in the external browser.
///
/// Completes with false when no application could open [url], and may throw
/// a platform exception: callers must handle both.
Future<bool> openLegalPage(String url) =>
    launchUrlString(url, mode: LaunchMode.externalApplication);
