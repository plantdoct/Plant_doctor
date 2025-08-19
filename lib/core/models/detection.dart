import 'package:hive/hive.dart';
import 'package:plant_analyzer/core/models/prediction.dart';
import 'package:uuid/uuid.dart';

part 'detection.g.dart';

@HiveType(typeId: 1)
class Detection extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String imagePath;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final List<Prediction> predictions;

  Detection({
    required this.imagePath,
    required this.timestamp,
    required this.predictions,
  }) : id = const Uuid().v4();

  String get plantName {
    if (predictions.isEmpty) return 'Unknown';
    return predictions.first.label.split('___').first.replaceAll('_', ' ');
  }

  String get diseaseStatus {
    if (predictions.isEmpty) return 'Unknown';
    final parts = predictions.first.label.split('___');
    if (parts.length < 2) return 'Unknown';
    final disease = parts[1].replaceAll('_', ' ');
    return disease == 'Healthy' ? 'Healthy' : disease;
  }

  bool get isHealthy {
    return diseaseStatus == 'Healthy';
  }
}
