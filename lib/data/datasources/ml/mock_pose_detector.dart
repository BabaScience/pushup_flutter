import 'dart:async';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import '../../../core/constants/pose_keypoints.dart';
import '../../models/pose_keypoint.dart';

/// Mock pose detector for testing without TensorFlow Lite
/// This simulates realistic pose detection for pushup movements
class MockPoseDetector {
  static MockPoseDetector? _instance;
  static MockPoseDetector get instance => _instance ??= MockPoseDetector._();
  MockPoseDetector._();

  bool _isInitialized = false;
  final math.Random _random = math.Random();
  
  // Simulation state
  double _simulationTime = 0.0;
  bool _isSimulatingPushup = false;
  int _pushupCycle = 0;

  bool get isInitialized => _isInitialized;

  /// Initialize the mock detector
  Future<void> initialize() async {
    // Simulate initialization delay
    await Future.delayed(const Duration(milliseconds: 500));
    _isInitialized = true;
  }

  /// Simulate pose detection with realistic pushup movement
  Future<List<PoseKeypointModel>> detectPose(CameraImage image) async {
    if (!_isInitialized) {
      throw Exception('Mock pose detector not initialized');
    }

    // Simulate processing delay
    await Future.delayed(const Duration(milliseconds: 16)); // ~60 FPS

    _simulationTime += 0.016; // 16ms per frame

    return _generateMockPose();
  }

  List<PoseKeypointModel> _generateMockPose() {
    final keypoints = <PoseKeypointModel>[];

    // Simulate a person in pushup position
    // The coordinates are normalized (0.0 to 1.0)
    
    // Simulate pushup movement - sinusoidal motion
    double pushupPhase = 0.0;
    if (_isSimulatingPushup) {
      // Complete pushup cycle every 3 seconds
      pushupPhase = math.sin(_simulationTime * math.pi * 2 / 3.0);
    }

    // Base positions (person facing camera in pushup position)
    final basePositions = {
      PoseKeypoint.nose: [0.5, 0.25],
      PoseKeypoint.leftEye: [0.48, 0.23],
      PoseKeypoint.rightEye: [0.52, 0.23],
      PoseKeypoint.leftEar: [0.46, 0.25],
      PoseKeypoint.rightEar: [0.54, 0.25],
      
      // Arms - these will move during pushup simulation
      PoseKeypoint.leftShoulder: [0.4, 0.35],
      PoseKeypoint.rightShoulder: [0.6, 0.35],
      PoseKeypoint.leftElbow: [0.3, 0.45],
      PoseKeypoint.rightElbow: [0.7, 0.45],
      PoseKeypoint.leftWrist: [0.25, 0.55],
      PoseKeypoint.rightWrist: [0.75, 0.55],
      
      // Body
      PoseKeypoint.leftHip: [0.42, 0.65],
      PoseKeypoint.rightHip: [0.58, 0.65],
      PoseKeypoint.leftKnee: [0.41, 0.80],
      PoseKeypoint.rightKnee: [0.59, 0.80],
      PoseKeypoint.leftAnkle: [0.40, 0.95],
      PoseKeypoint.rightAnkle: [0.60, 0.95],
    };

    // Add pushup movement simulation
    for (final entry in basePositions.entries) {
      final keypoint = entry.key;
      var x = entry.value[0];
      var y = entry.value[1];

      // Simulate pushup movement for relevant keypoints
      if (_isPushupKeypoint(keypoint)) {
        // Move body up and down during pushup
        final movementAmount = pushupPhase * 0.1; // 10% of screen height movement
        y += movementAmount;

        // Adjust arm angles during pushup
        if (keypoint == PoseKeypoint.leftElbow || keypoint == PoseKeypoint.rightElbow) {
          y += movementAmount * 1.5; // Elbows move more
        }
        if (keypoint == PoseKeypoint.leftWrist || keypoint == PoseKeypoint.rightWrist) {
          y += movementAmount * 0.5; // Wrists move less
        }
      }

      // Add small random noise for realism
      x += (_random.nextDouble() - 0.5) * 0.02;
      y += (_random.nextDouble() - 0.5) * 0.02;

      // Ensure coordinates stay within bounds
      x = x.clamp(0.0, 1.0);
      y = y.clamp(0.0, 1.0);

      // Generate confidence score (higher for important keypoints)
      double confidence = _getPushupKeypoint(keypoint) ? 
          0.8 + _random.nextDouble() * 0.2 : // 80-100% for important points
          0.5 + _random.nextDouble() * 0.3;   // 50-80% for others

      keypoints.add(PoseKeypointModel(
        keypoint: keypoint,
        x: x,
        y: y,
        confidence: confidence,
      ));
    }

    // Randomly start/stop pushup simulation
    if (_random.nextDouble() < 0.01) { // 1% chance per frame
      _isSimulatingPushup = !_isSimulatingPushup;
      if (_isSimulatingPushup) {
        _pushupCycle++;
      }
    }

    return keypoints;
  }

  bool _isPushupKeypoint(PoseKeypoint keypoint) {
    return [
      PoseKeypoint.leftShoulder,
      PoseKeypoint.rightShoulder,
      PoseKeypoint.leftElbow,
      PoseKeypoint.rightElbow,
      PoseKeypoint.leftWrist,
      PoseKeypoint.rightWrist,
      PoseKeypoint.leftHip,
      PoseKeypoint.rightHip,
    ].contains(keypoint);
  }

  bool _getPushupKeypoint(PoseKeypoint keypoint) {
    return PoseKeypoint.pushupKeypoints.contains(keypoint);
  }

  /// Simulate manual pushup trigger for testing
  void triggerPushupSimulation() {
    _isSimulatingPushup = true;
    _simulationTime = 0.0;
  }

  /// Stop pushup simulation
  void stopSimulation() {
    _isSimulatingPushup = false;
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
    _isInitialized = false;
  }
}