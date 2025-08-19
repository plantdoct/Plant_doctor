import 'package:hive/hive.dart';

part 'prediction.g.dart';

@HiveType(typeId: 2)
class Prediction {
  @HiveField(0)
  final String label;

  @HiveField(1)
  final double score;
  @HiveField(2)
  final String? description;
  @HiveField(3)
  final List<String>? prevention;
  @HiveField(4)
  final List<String>? control;

  Prediction({
    required this.label,
    required this.score,
    this.description,
    this.prevention,
    this.control,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      label: json['label'] as String,
      score: (json['score'] as num).toDouble(),
      description: null,
      prevention: null,
      control: null,
    );
  }
}
