import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class UniformClassifierService {
  Interpreter? _interpreter;

  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('uniform_model.tflite');
    } catch (e) {
      print('Failed to load uniform classification model: $e');
      throw Exception('Gagal memuat model klasifikasi pakaian');
    }
  }

  Future<String> classifyUniform(Uint8List imageBytes) async {
    if (_interpreter == null) {
      await loadModel();
    }

    // Preprocess image: resize to 224x224 and normalize
    final image = img.decodeImage(imageBytes);
    final resizedImage = img.copyResize(image!, width: 224, height: 224);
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
    final output = List.filled(1 * 5, 0).reshape([1, 5]); // 5 classes

    // Run inference
    _interpreter!.run(input, output);

    // Get predicted class
    final maxScore = output[0].reduce((a, b) => a > b ? a : b);
    final index = output[0].indexOf(maxScore);
    final classes = ['kakhy', 'putih-hitam', 'batik', 'korpri', 'olahraga'];

    return classes[index];
  }
}