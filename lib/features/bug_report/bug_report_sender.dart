// Sends a bug report to Back4App. Kept apart from the page so sending can be tested and changed without touching the form.

import 'package:file_picker/file_picker.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../core/network/internet_connectivity.dart';
import 'parse_attachment_file_stub.dart'
    if (dart.library.io) 'parse_attachment_file_io.dart'
    if (dart.library.js_interop) 'parse_attachment_file_web.dart'
    as platform;

/// Sends a report. The page takes one of these, so tests can pass a fake.
typedef BugReportSender = Future<void> Function(
  String title,
  String description,
  String? operatingSystem,
  PlatformFile? file, {
  required String? deviceModel,
  required String? operatingSystemVersion,
});

Future<void> sendBugReport(
  String title,
  String description,
  String? operatingSystem,
  PlatformFile? file, {
  required String? deviceModel,
  required String? operatingSystemVersion,
}) async {
  final model = deviceModel?.trim();
  final version = operatingSystemVersion?.trim();
  final system = operatingSystem?.trim();
  if ((system != null && system.isEmpty) ||
      (model != null && model.isEmpty) ||
      (version != null && version.isEmpty)) {
    throw ArgumentError('Device details cannot be blank when provided.');
  }
  final attachment = file == null
      ? null
      : platform.createParseAttachment(file, safeUploadName(file.name));
  final bugReport = ParseObject('BugReport')
    ..set('title', title)
    ..set('description', description);
  if (system != null) bugReport.set('operatingSystem', system);
  if (model != null) bugReport.set('deviceModel', model);
  if (version != null) bugReport.set('operatingSystemVersion', version);
  if (attachment != null) bugReport.set('file', attachment);
  final response = await bugReport.save();
  if (!response.success) {
    throw BugReportException(response.error?.code, response.error?.message);
  }
}

/// Back4App rejects names with letters such as č or ш, parentheses and most
/// other symbols (error 122), and names longer than 128 characters.
String safeUploadName(String name) {
  var safe = name.replaceAll(RegExp(r'[^A-Za-z0-9@. ~_-]'), '_');
  if (safe.length > 120) safe = safe.substring(safe.length - 120);
  return safe.startsWith(RegExp('[A-Za-z0-9_]')) ? safe : '_$safe';
}

class BugReportException implements Exception, PossibleConnectionFailure {
  const BugReportException(this.code, [this.message]);

  final int? code;

  /// The reason given by Back4App. For the log, not for the user.
  final String? message;

  @override
  bool get mayBeConnectionFailure =>
      code == null ||
      code == ParseError.otherCause ||
      code == ParseError.connectionFailed;

  @override
  String toString() => 'BugReportException(code: $code, message: $message)';
}
