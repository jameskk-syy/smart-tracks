import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

Future<String> processAndEncodeImage(
  File imageFile, {
  int width = 300,
  int quality = 85,
}) async {
  final bytes = await imageFile.readAsBytes();

  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw Exception("Failed to decode image");

  final resized = img.copyResize(decoded, width: width);
  final compressedJpg = img.encodeJpg(resized, quality: quality);

  return base64Encode(compressedJpg);
}
