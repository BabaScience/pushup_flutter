import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/pose_keypoints.dart';
import '../../models/pose_keypoint.dart';

class PoseDetector {
  static PoseDetector? _instance;
  static PoseDetector get instance => _instance ??= PoseDetector._();
  PoseDetector._();

  Interpreter? _interpreter;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  /// Initialize the pose detection model
  Future<void> initialize() async {
    try {
      _interpreter = await Interpreter.fromAsset(AppConstants.modelPath);
      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to load pose detection model: $e');
    }
  }

  /// Detect pose from camera image
  Future<List<PoseKeypointModel>> detectPose(CameraImage image) async {
    if (!_isInitialized || _interpreter == null) {
      throw Exception('Pose detector not initialized');
    }

    try {
      // Preprocess the image
      final inputTensor = await _preprocessImage(image);

      // Run inference
      final outputTensor = List.generate(1, (_) => 
        List.generate(1, (_) => 
          List.generate(17, (_) => 
            List.filled(3, 0.0)
          )
        )
      );
      
      _interpreter!.run(inputTensor, outputTensor);

      // Parse keypoints from output tensor [1, 1, 17, 3]
      return _parseKeypointsFromTensor(outputTensor);
    } catch (e) {
      throw Exception('Failed to detect pose: $e');
    }
  }

  /// Preprocess camera image for TensorFlow Lite model
  Future<List<List<List<List<int>>>>> _preprocessImage(CameraImage image) async {
    // Convert YUV420 to RGB
    final rgbImage = _convertYUV420ToRGB(image);
    
    // Resize to model input size
    final resizedImage = img.copyResize(
      rgbImage,
      width: AppConstants.inputSize,
      height: AppConstants.inputSize,
      interpolation: img.Interpolation.linear,
    );

    // Create 4D tensor [1, height, width, 3] with uint8 values (0-255)
    final inputTensor = List.generate(1, (batch) =>
      List.generate(AppConstants.inputSize, (y) =>
        List.generate(AppConstants.inputSize, (x) {
          final pixel = resizedImage.getPixel(x, y);
          return [
            pixel.r.toInt(), // Red channel (0-255)
            pixel.g.toInt(), // Green channel (0-255)
            pixel.b.toInt(), // Blue channel (0-255)
          ];
        })
      )
    );

    return inputTensor;
  }

  /// Convert YUV420 camera image to RGB
  img.Image _convertYUV420ToRGB(CameraImage image) {
    final int width = image.width;
    final int height = image.height;
    final int uvRowStride = image.planes[1].bytesPerRow;
    final int uvPixelStride = image.planes[1].bytesPerPixel!;

    final img.Image rgbImage = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final int uvIndex = uvPixelStride * (x / 2).floor() + uvRowStride * (y / 2).floor();
        final int index = y * width + x;

        final yp = image.planes[0].bytes[index];
        final up = image.planes[1].bytes[uvIndex];
        final vp = image.planes[2].bytes[uvIndex];

        int r = (yp + vp * 1436 / 1024 - 179).round().clamp(0, 255);
        int g = (yp - up * 46549 / 131072 + 44 - vp * 93604 / 131072 + 91).round().clamp(0, 255);
        int b = (yp + up * 1814 / 1024 - 227).round().clamp(0, 255);

        rgbImage.setPixel(x, y, img.ColorRgb8(r, g, b));
      }
    }

    return rgbImage;
  }

  /// Parse keypoints from 4D tensor output [1, 1, 17, 3]
  List<PoseKeypointModel> _parseKeypointsFromTensor(List<List<List<List<double>>>> output) {
    final keypoints = <PoseKeypointModel>[];
    
    // Extract keypoints from [1, 1, 17, 3] tensor
    final keypointData = output[0][0]; // Get the [17, 3] array
    
    for (int i = 0; i < PoseKeypoint.values.length && i < keypointData.length; i++) {
      final keypoint = PoseKeypointModel.fromTFLite(
        PoseKeypoint.values[i],
        [
          keypointData[i][0],    // y coordinate (normalized 0-1)
          keypointData[i][1],    // x coordinate (normalized 0-1)
          keypointData[i][2],    // confidence score (0-1)
        ],
      );

      keypoints.add(keypoint);
    }

    return keypoints;
  }

  /// Parse TensorFlow Lite output to keypoints (legacy Float32List format)
  List<PoseKeypointModel> _parseKeypoints(Float32List output) {
    final keypoints = <PoseKeypointModel>[];

    for (int i = 0; i < PoseKeypoint.values.length; i++) {
      final baseIndex = i * 3;
      final keypoint = PoseKeypointModel.fromTFLite(
        PoseKeypoint.values[i],
        [
          output[baseIndex],     // y
          output[baseIndex + 1], // x
          output[baseIndex + 2], // confidence
        ],
      );

      keypoints.add(keypoint);
    }

    return keypoints;
  }

  /// Filter keypoints by confidence threshold
  List<PoseKeypointModel> filterReliableKeypoints(List<PoseKeypointModel> keypoints) {
    return keypoints.where((kp) => kp.isReliable).toList();
  }

  /// Get essential keypoints for pushup detection
  List<PoseKeypointModel> getEssentialKeypoints(List<PoseKeypointModel> keypoints) {
    final essentialIndices = PoseKeypoint.pushupKeypoints.map((kp) => kp.index).toSet();
    return keypoints.where((kp) => essentialIndices.contains(kp.keypoint.index)).toList();
  }

  /// Dispose resources
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}