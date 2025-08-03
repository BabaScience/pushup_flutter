import 'dart:math' as dart_math;
import 'package:equatable/equatable.dart';
import '../../core/constants/pose_keypoints.dart';

class PoseKeypointModel extends Equatable {
  final PoseKeypoint keypoint;
  final double x;
  final double y;
  final double confidence;

  const PoseKeypointModel({
    required this.keypoint,
    required this.x,
    required this.y,
    required this.confidence,
  });

  /// Check if this keypoint is reliable enough for processing
  bool get isReliable => confidence >= PoseKeypoint.minConfidence;

  /// Convert normalized coordinates to screen coordinates
  PoseKeypointModel toScreenCoordinates(double screenWidth, double screenHeight) {
    return PoseKeypointModel(
      keypoint: keypoint,
      x: x * screenWidth,
      y: y * screenHeight,
      confidence: confidence,
    );
  }

  /// Create from TensorFlow Lite output
  factory PoseKeypointModel.fromTFLite(
    PoseKeypoint keypoint,
    List<double> data,
  ) {
    return PoseKeypointModel(
      keypoint: keypoint,
      y: data[0], // Note: TFLite returns y, x, confidence
      x: data[1],
      confidence: data[2],
    );
  }

  /// Calculate distance to another keypoint
  double distanceTo(PoseKeypointModel other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return (dx * dx + dy * dy);
  }

  /// Calculate angle between three keypoints (this is the vertex)
  double angleBetween(PoseKeypointModel p1, PoseKeypointModel p2) {
    final v1x = p1.x - x;
    final v1y = p1.y - y;
    final v2x = p2.x - x;
    final v2y = p2.y - y;

    final dot = v1x * v2x + v1y * v2y;
    final det = v1x * v2y - v1y * v2x;
    
    return (dart_math.atan2(det, dot) * 180 / dart_math.pi).abs();
  }

  @override
  List<Object?> get props => [keypoint, x, y, confidence];

  @override
  String toString() {
    return 'PoseKeypointModel(${keypoint.label}: x=$x, y=$y, conf=$confidence)';
  }
}