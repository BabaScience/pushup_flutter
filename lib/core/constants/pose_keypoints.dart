enum PoseKeypoint {
  nose(0, 'Nose'),
  leftEye(1, 'Left Eye'),
  rightEye(2, 'Right Eye'),
  leftEar(3, 'Left Ear'),
  rightEar(4, 'Right Ear'),
  leftShoulder(5, 'Left Shoulder'),
  rightShoulder(6, 'Right Shoulder'),
  leftElbow(7, 'Left Elbow'),
  rightElbow(8, 'Right Elbow'),
  leftWrist(9, 'Left Wrist'),
  rightWrist(10, 'Right Wrist'),
  leftHip(11, 'Left Hip'),
  rightHip(12, 'Right Hip'),
  leftKnee(13, 'Left Knee'),
  rightKnee(14, 'Right Knee'),
  leftAnkle(15, 'Left Ankle'),
  rightAnkle(16, 'Right Ankle');

  const PoseKeypoint(this.keypointIndex, this.label);

  final int keypointIndex;
  final String label;

  /// Essential keypoints for pushup detection
  static const List<PoseKeypoint> pushupKeypoints = [
    leftShoulder,
    rightShoulder,
    leftElbow,
    rightElbow,
    leftWrist,
    rightWrist,
    leftHip,
    rightHip,
  ];

  /// Confidence threshold for keypoint detection
  static const double minConfidence = 0.05;
}