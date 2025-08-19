import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:inference/inference.dart';
import '../models/prediction.dart';

class PlantDiseaseClassifier {
  late CandleSession _session;
  late Map<int, ClassMeta> _meta;

  Future<void> initialize() async {
    debugPrint('[PlantDiseaseClassifier] Initializing session...');
    _session =
        await CandleSession.fromPyTorch('assets/model_files/classifier.pt');
    final jsonStr =
        await rootBundle.loadString('assets/model_files/class_metadata.json');
    final raw = json.decode(jsonStr) as Map<String, dynamic>;
    _meta = raw.map((k, v) => MapEntry(int.parse(k), ClassMeta.fromJson(v)));
    debugPrint('[PlantDiseaseClassifier] Initialization complete.');
  }

  Future<Prediction> classify(File file) async {
    debugPrint('[PlantDiseaseClassifier] Classifying image: ${file.path}');
    final input = await ImageInput.fromFile(file);
    final result = await _session.predict(input);
    final top1 = result.topK(1).first;
    final idx = top1.classIndex;
    final confidence = top1.confidence;
    final meta = _meta[idx]!;
    return Prediction(
      label: meta.name,
      score: confidence,
      description: meta.description,
      prevention: meta.prevention,
      control: meta.control,
    );
  }

  void dispose() {
    _session.dispose();
    debugPrint('[PlantDiseaseClassifier] Disposed session.');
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
