import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class FaceRecognitionService {
  Interpreter? _interpreter;

  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('facenet.tflite');
    } catch (e) {
      print('Failed to load FaceNet model: $e');
      throw Exception('Gagal memuat model pengenalan wajah');
    }
  }

  Future<List<double>> getFaceEmbedding(Uint8List imageBytes) async {
    if (_interpreter == null) {
      await loadModel();
    }

    // Preprocess image: resize to 160x160 and normalize
    final image = img.decodeImage(imageBytes);
    final resizedImage = img.copyResize(image!, width: 160, height: 160);
    final imageMatrix = List.generate(
      resizedImage.height,
      (y) => List.generate(
        resizedImage.width,
        (x) {
          final pixel = resizedImage.getPixel(x, y);
          return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
        },
      ),
    );

    // Prepare input tensor
    final input = [imageMatrix];
    final output = List.filled(1 * 128, 0).reshape([1, 128]);

    // Run inference
    _interpreter!.run(input, output);

    return output[0];
  }

  double compareEmbeddings(List<double> embedding1, List<double> embedding2) {
    double sum = 0;
    for (int i = 0; i < embedding1.length; i++) {
      sum += (embedding1[i] - embedding2[i]) * (embedding1[i] - embedding2[i]);
    }
    return sum;
  }

  Future<bool> isFaceMatch(Uint8List imageBytes, String storedFaceHash) async {
    final currentEmbedding = await getFaceEmbedding(imageBytes);
    
    // Convert storedFaceHash (string) to List<double>
    final storedEmbedding = storedFaceHash
        .split(',')
        .map((s) => double.parse(s))
        .toList();
    
    final distance = compareEmbeddings(currentEmbedding, storedEmbedding);
    return distance < 0.6; // Threshold
  }
}