import 'package:hive/hive.dart';
import '../models/detection.dart';

class LocalStorageService {
  late Box<Detection> _detectionBox;

  Future<void> init() async {
    _detectionBox = Hive.box<Detection>('detections');
  }

  Future<void> saveDetection(Detection detection) async {
    await _detectionBox.put(detection.id, detection);
  }

  List<Detection> getDetections() {
    return _detectionBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Detection? getDetection(String id) {
    return _detectionBox.get(id);
  }

  Future<void> deleteDetection(String id) async {
    await _detectionBox.delete(id);
  }
}
