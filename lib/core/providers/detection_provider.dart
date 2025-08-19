import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:plant_analyzer/core/models/detection.dart';
import 'package:plant_analyzer/core/services/plant_disease_classifier.dart';
import 'package:plant_analyzer/core/services/local_storage_service.dart';
import 'package:uuid/uuid.dart';

class DetectionProvider extends ChangeNotifier {
  final PlantDiseaseClassifier _classifier = PlantDiseaseClassifier();
  final LocalStorageService _localStorageService = LocalStorageService();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  List<Detection> _detections = [];
  List<Detection> get detections => _detections;

  Detection? _currentDetection;
  Detection? get currentDetection => _currentDetection;

  DetectionProvider() {
    _init();
  }

  Future<void> _init() async {
    await _localStorageService.init();
    await _classifier.initialize();
    loadDetections();
  }

  void loadDetections() {
    _detections = _localStorageService.getDetections();
    notifyListeners();
  }

  Future<bool> performDetection(ImageSource source) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final imageFile = await _pickAndSaveImage(source);
      if (imageFile == null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final prediction = await _classifier.classify(imageFile);
      final predictions = [prediction];

      final detection = Detection(
        imagePath: imageFile.path,
        timestamp: DateTime.now(),
        predictions: predictions,
      );

      _currentDetection = detection;
      await _localStorageService.saveDetection(detection);
      loadDetections();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<File?> _pickAndSaveImage(ImageSource source) async {
    final hasPermission = await _requestPermission(source);
    if (!hasPermission) {
      _error = 'Permission not granted';
      return null;
    }

    final pickedFile = await _imagePicker.pickImage(source: source);
    if (pickedFile == null) return null;

    final directory = await getApplicationDocumentsDirectory();
    final fileName = '${const Uuid().v4()}.jpg';
    final savedImage =
        await File(pickedFile.path).copy('${directory.path}/$fileName');
    return savedImage;
  }

  Future<bool> _requestPermission(ImageSource source) async {
    PermissionStatus status;
    if (source == ImageSource.camera) {
      status = await Permission.camera.request();
    } else {
      status = await Permission.photos.request();
    }
    return status.isGranted;
  }

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }
}
