import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

ParseFileBase createParseAttachment(
  PlatformFile file,
  String name,
) {
  final path = file.path;
  if (path == null || path.isEmpty) {
    throw const FormatException('The selected file has no local path.');
  }
  return ParseFile(File(path), name: name);
}
