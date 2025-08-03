import '../constants/pushup_states.dart';
import '../constants/pose_keypoints.dart';
import '../../data/models/pose_keypoint.dart';
import 'dart:math' as math;

class PushupAnalysisResult {
  final PushupState state;
  final int repCount;
  final double formScore;
  final String? feedback;
  final Map<String, dynamic> metrics;

  const PushupAnalysisResult({
    required this.state,
    required this.repCount,
    required this.formScore,
    this.feedback,
    required this.metrics,
  });
}

class PushupStateMachine {
  PushupState _currentState = PushupState.initial;
  int _repCount = 0;
  double _currentFormScore = 0.0;
  
  // State tracking variables
  double _lastElbowAngle = 0.0;
  int _framesSinceStateChange = 0;
  List<double> _elbowAngleHistory = [];
  
  // Thresholds
  static const double _bottomThreshold = 90.0; // degrees
  static const double _topThreshold = 160.0; // degrees
  static const double _movementThreshold = 5.0; // degrees per frame
  static const int _minFramesInState = 5; // Prevent rapid state changes

  PushupState get currentState => _currentState;
  int get repCount => _repCount;

  PushupAnalysisResult processFrame(List<PoseKeypointModel> keypoints) {
    _framesSinceStateChange++;

    print('keypoints: $keypoints');
    
    // Extract key angles and positions
    final analysis = _analyzeKeypoints(keypoints);
    
    if (analysis == null) {
      return PushupAnalysisResult(
        state: _currentState,
        repCount: _repCount,
        formScore: _currentFormScore,
        feedback: 'Unable to detect pose properly',
        metrics: {},
      );
    }

    final elbowAngle = analysis['elbowAngle'] as double;
    final bodyAlignment = analysis['bodyAlignment'] as double;
    
    // Update angle history for smoothing
    _elbowAngleHistory.add(elbowAngle);
    if (_elbowAngleHistory.length > 10) {
      _elbowAngleHistory.removeAt(0);
    }
    
    final smoothedAngle = _elbowAngleHistory.reduce((a, b) => a + b) / _elbowAngleHistory.length;
    
    // Process state machine
    final previousState = _currentState;
    _processStateMachine(smoothedAngle, bodyAlignment);
    
    if (previousState != _currentState) {
      _framesSinceStateChange = 0;
    }
    
    _lastElbowAngle = smoothedAngle;
    
    return PushupAnalysisResult(
      state: _currentState,
      repCount: _repCount,
      formScore: _currentFormScore,
      feedback: _generateFeedback(analysis),
      metrics: analysis,
    );
  }

  void _processStateMachine(double elbowAngle, double bodyAlignment) {
    switch (_currentState) {
      case PushupState.initial:
        if (_isValidStartPosition(elbowAngle, bodyAlignment)) {
          _transitionTo(PushupState.ready);
        }
        break;

      case PushupState.ready:
        if (_hasMovementStarted(elbowAngle) && _framesSinceStateChange > _minFramesInState) {
          _transitionTo(PushupState.detecting);
        }
        break;

      case PushupState.detecting:
        if (_isDescendingMotion(elbowAngle)) {
          _transitionTo(PushupState.descending);
        }
        break;

      case PushupState.descending:
        if (_isAtBottom(elbowAngle)) {
          _transitionTo(PushupState.bottom);
        } else if (_isInvalidForm(bodyAlignment)) {
          _transitionTo(PushupState.ready);
        }
        break;

      case PushupState.bottom:
        if (_isAscendingMotion(elbowAngle) && _framesSinceStateChange > _minFramesInState) {
          _transitionTo(PushupState.ascending);
        }
        break;

      case PushupState.ascending:
        if (_isAtTop(elbowAngle)) {
          _incrementRepCount();
          _transitionTo(PushupState.complete);
        }
        break;

      case PushupState.complete:
        _transitionTo(PushupState.ready);
        break;
    }
  }

  Map<String, dynamic>? _analyzeKeypoints(List<PoseKeypointModel> keypoints) {
    // Find required keypoints
    final leftShoulder = _findKeypoint(keypoints, PoseKeypoint.leftShoulder);
    final rightShoulder = _findKeypoint(keypoints, PoseKeypoint.rightShoulder);
    final leftElbow = _findKeypoint(keypoints, PoseKeypoint.leftElbow);
    final rightElbow = _findKeypoint(keypoints, PoseKeypoint.rightElbow);
    final leftWrist = _findKeypoint(keypoints, PoseKeypoint.leftWrist);
    final rightWrist = _findKeypoint(keypoints, PoseKeypoint.rightWrist);
    final leftHip = _findKeypoint(keypoints, PoseKeypoint.leftHip);
    final rightHip = _findKeypoint(keypoints, PoseKeypoint.rightHip);

    // Check if all required keypoints are detected
    if ([leftShoulder, rightShoulder, leftElbow, rightElbow, leftWrist, rightWrist, leftHip, rightHip]
        .any((kp) => kp == null || !kp.isReliable)) {
      return null;
    }

    // Calculate elbow angles (average of both arms)
    final leftElbowAngle = leftElbow!.angleBetween(leftShoulder!, leftWrist!);
    final rightElbowAngle = rightElbow!.angleBetween(rightShoulder!, rightWrist!);
    final avgElbowAngle = (leftElbowAngle + rightElbowAngle) / 2;

    // Calculate body alignment (should be straight line)
    final bodyAlignment = _calculateBodyAlignment(leftShoulder, leftHip!, rightShoulder, rightHip!);

    // Calculate form score
    final formScore = _calculateFormScore(avgElbowAngle, bodyAlignment);

    return {
      'elbowAngle': avgElbowAngle,
      'leftElbowAngle': leftElbowAngle,
      'rightElbowAngle': rightElbowAngle,
      'bodyAlignment': bodyAlignment,
      'formScore': formScore,
    };
  }

  PoseKeypointModel? _findKeypoint(List<PoseKeypointModel> keypoints, PoseKeypoint target) {
    try {
      return keypoints.firstWhere((kp) => kp.keypoint == target);
    } catch (e) {
      return null;
    }
  }

  double _calculateBodyAlignment(
    PoseKeypointModel leftShoulder,
    PoseKeypointModel leftHip,
    PoseKeypointModel rightShoulder,
    PoseKeypointModel rightHip,
  ) {
    // Calculate the angle between shoulder-hip line and horizontal
    final shoulderMidX = (leftShoulder.x + rightShoulder.x) / 2;
    final shoulderMidY = (leftShoulder.y + rightShoulder.y) / 2;
    final hipMidX = (leftHip.x + rightHip.x) / 2;
    final hipMidY = (leftHip.y + rightHip.y) / 2;

    final angle = math.atan2(hipMidY - shoulderMidY, hipMidX - shoulderMidX);
    return angle.abs() * 180 / math.pi;
  }

  double _calculateFormScore(double elbowAngle, double bodyAlignment) {
    // Perfect form: straight body (alignment near 0°), proper elbow range
    double score = 1.0;

    // Penalize poor body alignment (should be close to straight)
    if (bodyAlignment > 15.0) {
      score -= (bodyAlignment - 15.0) / 45.0; // Max penalty at 60°
    }

    // Reward proper elbow angle range
    if (elbowAngle < 60 || elbowAngle > 180) {
      score -= 0.2; // Penalty for extreme angles
    }

    return math.max(0.0, math.min(1.0, score));
  }

  bool _isValidStartPosition(double elbowAngle, double bodyAlignment) {
    return elbowAngle > _topThreshold && bodyAlignment < 20.0;
  }

  bool _hasMovementStarted(double elbowAngle) {
    return (_lastElbowAngle - elbowAngle).abs() > _movementThreshold;
  }

  bool _isDescendingMotion(double elbowAngle) {
    return elbowAngle < _lastElbowAngle - _movementThreshold;
  }

  bool _isAtBottom(double elbowAngle) {
    return elbowAngle <= _bottomThreshold;
  }

  bool _isAscendingMotion(double elbowAngle) {
    return elbowAngle > _lastElbowAngle + _movementThreshold;
  }

  bool _isAtTop(double elbowAngle) {
    return elbowAngle >= _topThreshold;
  }

  bool _isInvalidForm(double bodyAlignment) {
    return bodyAlignment > 30.0; // Too much body bend
  }

  void _transitionTo(PushupState newState) {
    _currentState = newState;
    _framesSinceStateChange = 0;
  }

  void _incrementRepCount() {
    _repCount++;
  }

  String? _generateFeedback(Map<String, dynamic> analysis) {
    final bodyAlignment = analysis['bodyAlignment'] as double;
    final elbowAngle = analysis['elbowAngle'] as double;

    if (bodyAlignment > 25.0) {
      return 'Keep your body straight - avoid sagging or arching';
    }

    if (_currentState == PushupState.descending && elbowAngle > 120) {
      return 'Go lower - aim for 90° elbow angle';
    }

    if (_currentState == PushupState.ascending && elbowAngle < 140) {
      return 'Push all the way up - full extension';
    }

    return null; // Good form
  }

  void reset() {
    _currentState = PushupState.initial;
    _repCount = 0;
    _currentFormScore = 0.0;
    _lastElbowAngle = 0.0;
    _framesSinceStateChange = 0;
    _elbowAngleHistory.clear();
  }
}