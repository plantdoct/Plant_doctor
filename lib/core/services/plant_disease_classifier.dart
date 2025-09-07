import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pytorch_lite/pytorch_lite.dart';
import '../models/prediction.dart';

class PlantDiseaseClassifier {
  late ClassificationModel _model;
  late Map<int, ClassMeta> _meta;

  Future<void> initialize() async {
    try {
      debugPrint('[PlantDiseaseClassifier] Initializing pytorch_lite model...');
      // Load class metadata to know class mapping
      final jsonStr = await rootBundle.loadString(
        'assets/model_files/class_metadata.json',
      );
      final raw = json.decode(jsonStr) as Map<String, dynamic>;
      _meta = raw.map((k, v) => MapEntry(int.parse(k), ClassMeta.fromJson(v)));

      final numClasses = _meta.length;
      debugPrint(
        '[PlantDiseaseClassifier] Loading model with $numClasses classes...',
      );

      // Order: path, imageWidth, imageHeight, numberOfClasses
      _model = await PytorchLite.loadClassificationModel(
        'assets/model_files/classifier.pt',
        224,
        224,
        numClasses,
      );
      debugPrint('[PlantDiseaseClassifier] Initialization complete.');
    } catch (e, stackTrace) {
      debugPrint('[PlantDiseaseClassifier] Initialization failed: $e');
      debugPrint('[PlantDiseaseClassifier] Stack trace: $stackTrace');
      throw Exception('Failed to initialize PyTorch model: $e');
    }
  }

  Future<Prediction> classify(File file) async {
    try {
      debugPrint('[PlantDiseaseClassifier] Classifying image: ${file.path}');
      final bytes = await file.readAsBytes();
      debugPrint(
        '[PlantDiseaseClassifier] Image bytes loaded: ${bytes.length}',
      );

      final probabilities = await _model.getImagePredictionListProbabilities(
        bytes,
        mean: torchVisionNormMeanRGB,
        std: torchVisionNormSTDRGB,
      );

      if (probabilities.isEmpty) {
        throw Exception('Empty prediction list from pytorch_lite');
      }

      debugPrint(
        '[PlantDiseaseClassifier] Received ${probabilities.length} predictions',
      );

      int topIdx = 0;
      double topVal = probabilities[0];
      for (int i = 1; i < probabilities.length; i++) {
        if (probabilities[i] > topVal) {
          topVal = probabilities[i];
          topIdx = i;
        }
      }

      final meta = _meta[topIdx];
      if (meta == null) {
        throw Exception('No metadata found for class index $topIdx');
      }

      // Randomly select up to 3 prevention and control items
      final selectedPrevention = _getRandomItems(meta.prevention, 3);
      final selectedControl = _getRandomItems(meta.control, 3);

      debugPrint(
        '[PlantDiseaseClassifier] Classification complete: ${meta.name} (${(topVal * 100).toStringAsFixed(1)}%)',
      );

      return Prediction(
        label: meta.name,
        score: topVal,
        description: meta.description,
        prevention: selectedPrevention,
        control: selectedControl,
      );
    } catch (e, stackTrace) {
      debugPrint('[PlantDiseaseClassifier] Classification failed: $e');
      debugPrint('[PlantDiseaseClassifier] Stack trace: $stackTrace');
      throw Exception('Failed to classify image: $e');
    }
  }

  void dispose() {
    debugPrint('[PlantDiseaseClassifier] Disposed.');
  }

  // Helper method to get random items from a list
  List<String> _getRandomItems(List<String> items, int maxCount) {
    if (items.length <= maxCount) return items;

    final random = Random();
    final shuffledItems = List<String>.from(items);
    shuffledItems.shuffle(random);
    return shuffledItems.take(maxCount).toList();
  }
}

class ClassMeta {
  final String name;
  final String description;
  final List<String> prevention;
  final List<String> control;

  ClassMeta({
    required this.name,
    required this.description,
    required this.prevention,
    required this.control,
  });

  factory ClassMeta.fromJson(Map<String, dynamic> j) => ClassMeta(
    name: j['name'] as String,
    description: j['description'] as String,
    prevention: List<String>.from(j['prevention'] as List),
    control: List<String>.from(j['control'] as List),
  );
}
