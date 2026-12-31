import 'package:file_picker/file_picker.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

ParseFileBase createParseAttachment(
  PlatformFile file,
  String name,
) {
  final bytes = file.bytes;
  if (bytes == null) {
    throw const FormatException('The selected file has no content.');
  }
  return ParseWebFile(bytes, name: name);
}
