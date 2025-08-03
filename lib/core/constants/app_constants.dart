class AppConstants {
  // App Information
  static const String appName = 'PushUp Pro';
  static const String appVersion = '1.0.0';

  // Camera Settings
  static const int targetFPS = 30;
  static const int skipFrames = 2; // Process every 3rd frame

  // ML Model Configuration
  static const String modelPath = 'assets/models/movenet_thunder.tflite';
  static const int inputSize = 256;
  static const double confidenceThreshold = 0.7;
  static const int maxDetections = 1;

  // Database Configuration
  static const String databaseName = 'pushup_pro.db';
  static const int databaseVersion = 1;

  // Performance Thresholds
  static const double elbowAngleThreshold = 90.0; // degrees
  static const double formScoreThreshold = 0.7;
  static const int maxSessionDuration = 3600; // seconds (1 hour)

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 8.0;
  static const Duration animationDuration = Duration(milliseconds: 300);
}