import 'package:flutter/material.dart';
import '../../../data/models/pose_keypoint.dart';
import '../../../core/constants/pose_keypoints.dart';
import '../../../services/camera_service.dart';

class PoseOverlay extends StatelessWidget {
  final List<PoseKeypointModel> keypoints;
  final Size screenSize;

  const PoseOverlay({
    Key? key,
    required this.keypoints,
    required this.screenSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (keypoints.isEmpty) return const SizedBox.shrink();

    return CustomPaint(
      size: screenSize,
      painter: PosePainter(keypoints: keypoints, screenSize: screenSize),
    );
  }
}

class PosePainter extends CustomPainter {
  final List<PoseKeypointModel> keypoints;
  final Size screenSize;

  PosePainter({required this.keypoints, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final keypointPaint = Paint()
      ..style = PaintingStyle.fill;

    // Convert keypoints to screen coordinates
    final screenKeypoints = keypoints.map((kp) {
      final screenCoords = CameraService.instance.cameraToScreen(
        kp.x,
        kp.y,
        screenSize,
      );
      return PoseKeypointModel(
        keypoint: kp.keypoint,
        x: screenCoords.dx,
        y: screenCoords.dy,
        confidence: kp.confidence,
      );
    }).toList();

    // Draw skeleton connections
    _drawSkeleton(canvas, screenKeypoints, paint);

    // Draw keypoints
    _drawKeypoints(canvas, screenKeypoints, keypointPaint);
  }

  void _drawSkeleton(Canvas canvas, List<PoseKeypointModel> keypoints, Paint paint) {
    // Define skeleton connections (bones)
    final connections = [
      // Head
      [PoseKeypoint.nose, PoseKeypoint.leftEye],
      [PoseKeypoint.nose, PoseKeypoint.rightEye],
      [PoseKeypoint.leftEye, PoseKeypoint.leftEar],
      [PoseKeypoint.rightEye, PoseKeypoint.rightEar],
      
      // Torso
      [PoseKeypoint.leftShoulder, PoseKeypoint.rightShoulder],
      [PoseKeypoint.leftShoulder, PoseKeypoint.leftHip],
      [PoseKeypoint.rightShoulder, PoseKeypoint.rightHip],
      [PoseKeypoint.leftHip, PoseKeypoint.rightHip],
      
      // Arms
      [PoseKeypoint.leftShoulder, PoseKeypoint.leftElbow],
      [PoseKeypoint.leftElbow, PoseKeypoint.leftWrist],
      [PoseKeypoint.rightShoulder, PoseKeypoint.rightElbow],
      [PoseKeypoint.rightElbow, PoseKeypoint.rightWrist],
      
      // Legs
      [PoseKeypoint.leftHip, PoseKeypoint.leftKnee],
      [PoseKeypoint.leftKnee, PoseKeypoint.leftAnkle],
      [PoseKeypoint.rightHip, PoseKeypoint.rightKnee],
      [PoseKeypoint.rightKnee, PoseKeypoint.rightAnkle],
    ];

    for (final connection in connections) {
      final point1 = _findKeypoint(keypoints, connection[0]);
      final point2 = _findKeypoint(keypoints, connection[1]);

      if (point1 != null && point2 != null && 
          point1.isReliable && point2.isReliable) {
        // Color based on connection importance for pushups
        paint.color = _getConnectionColor(connection[0], connection[1]);
        
        canvas.drawLine(
          Offset(point1.x, point1.y),
          Offset(point2.x, point2.y),
          paint,
        );
      }
    }
  }

  void _drawKeypoints(Canvas canvas, List<PoseKeypointModel> keypoints, Paint paint) {
    for (final keypoint in keypoints) {
      if (!keypoint.isReliable) continue;

      // Color based on keypoint importance for pushups
      paint.color = _getKeypointColor(keypoint.keypoint);
      
      // Size based on confidence
      final radius = 4.0 + (keypoint.confidence * 4.0);
      
      canvas.drawCircle(
        Offset(keypoint.x, keypoint.y),
        radius,
        paint,
      );

      // Draw confidence indicator
      if (keypoint.confidence > 0.8) {
        paint.color = Colors.white;
        canvas.drawCircle(
          Offset(keypoint.x, keypoint.y),
          radius * 0.3,
          paint,
        );
      }
    }
  }

  PoseKeypointModel? _findKeypoint(List<PoseKeypointModel> keypoints, PoseKeypoint target) {
    try {
      return keypoints.firstWhere((kp) => kp.keypoint == target);
    } catch (e) {
      return null;
    }
  }

  Color _getConnectionColor(PoseKeypoint point1, PoseKeypoint point2) {
    // Highlight important connections for pushup analysis
    final importantConnections = {
      PoseKeypoint.leftShoulder,
      PoseKeypoint.rightShoulder,
      PoseKeypoint.leftElbow,
      PoseKeypoint.rightElbow,
      PoseKeypoint.leftWrist,
      PoseKeypoint.rightWrist,
      PoseKeypoint.leftHip,
      PoseKeypoint.rightHip,
    };

    if (importantConnections.contains(point1) && 
        importantConnections.contains(point2)) {
      return Colors.cyan;
    }
    
    return Colors.white.withOpacity(0.7);
  }

  Color _getKeypointColor(PoseKeypoint keypoint) {
    // Color code keypoints by importance for pushup detection
    if (PoseKeypoint.pushupKeypoints.contains(keypoint)) {
      switch (keypoint) {
        case PoseKeypoint.leftElbow:
        case PoseKeypoint.rightElbow:
          return Colors.red; // Most important for angle calculation
        case PoseKeypoint.leftShoulder:
        case PoseKeypoint.rightShoulder:
        case PoseKeypoint.leftWrist:
        case PoseKeypoint.rightWrist:
          return Colors.orange; // Important for form analysis
        case PoseKeypoint.leftHip:
        case PoseKeypoint.rightHip:
          return Colors.yellow; // Important for body alignment
        default:
          return Colors.cyan;
      }
    }
    
    return Colors.white.withOpacity(0.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    if (oldDelegate is PosePainter) {
      return keypoints != oldDelegate.keypoints;
    }
    return true;
  }
}