import 'dart:math';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class RecognitionService {
  static Future<Interpreter> loadFaceNetModel(String assetPath) async {
    return await Interpreter.fromAsset(assetPath);
  }

static Future<List<double>> extractEmbedding({
  required Interpreter interpreter,
  required Uint8List imageBytes,
}) async {
  final decoded = img.decodeImage(imageBytes);
  if (decoded == null) throw Exception("Invalid image");

  final resized = img.copyResize(decoded, width: 112, height: 112);

  final input = List<double>.filled(1 * 112 * 112 * 3, 0.0);
  int pixelIndex = 0;

  for (int y = 0; y < 112; y++) {
    for (int x = 0; x < 112; x++) {
      final pixel = resized.getPixel(x, y);
      input[pixelIndex++] = (pixel.r - 128) / 128;
      input[pixelIndex++] = (pixel.g - 128) / 128;
      input[pixelIndex++] = (pixel.b - 128) / 128;
    }
  }

  final reshapedInput = input.reshape([1, 112, 112, 3]);

  // ✅ Update output shape to match model's output size
  final output = List.filled(192, 0.0).reshape([1, 192]);

  interpreter.run(reshapedInput, output);

  return List<double>.from(output[0]);
}

  static double cosineSimilarity(List<double> e1, List<double> e2) {
    double dot = 0.0, normA = 0.0, normB = 0.0;
    for (int i = 0; i < e1.length; i++) {
      dot += e1[i] * e2[i];
      normA += e1[i] * e1[i];
      normB += e2[i] * e2[i];
    }
    return dot / (sqrt(normA) * sqrt(normB));
  }
}
