import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

class CameraService {
  static CameraService? _instance;
  static CameraService get instance => _instance ??= CameraService._();
  CameraService._();

  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  StreamController<CameraImage>? _frameStreamController;

  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;
  Stream<CameraImage>? get frameStream => _frameStreamController?.stream;

  /// Initialize camera service
  Future<void> initialize() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw Exception('No cameras available');
      }

      // Use front camera for selfie-style workout
      final frontCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras.first,
      );

      _controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      _isInitialized = true;

      // Set up frame stream
      _frameStreamController = StreamController<CameraImage>();
    } catch (e) {
      throw Exception('Failed to initialize camera: $e');
    }
  }

  /// Start camera preview and frame streaming
  Future<void> startPreview() async {
    if (!_isInitialized || _controller == null) {
      throw Exception('Camera not initialized');
    }

    try {
      await _controller!.startImageStream((CameraImage image) {
        _frameStreamController?.add(image);
      });
    } catch (e) {
      throw Exception('Failed to start camera preview: $e');
    }
  }

  /// Stop camera preview and frame streaming
  Future<void> stopPreview() async {
    if (_controller != null && _controller!.value.isStreamingImages) {
      await _controller!.stopImageStream();
    }
  }

  /// Dispose camera resources
  Future<void> dispose() async {
    await stopPreview();
    await _controller?.dispose();
    await _frameStreamController?.close();
    _controller = null;
    _frameStreamController = null;
    _isInitialized = false;
  }

  /// Switch between front and back camera
  Future<void> switchCamera() async {
    if (_cameras.length < 2) return;

    final currentCamera = _controller?.description;
    final newCamera = _cameras.firstWhere(
      (camera) => camera != currentCamera,
    );

    await dispose();
    
    _controller = CameraController(
      newCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();
    _isInitialized = true;
    _frameStreamController = StreamController<CameraImage>();
  }

  /// Get camera preview size
  Size? get previewSize {
    if (!_isInitialized || _controller == null) return null;
    return _controller!.value.previewSize;
  }

  /// Convert camera coordinates to screen coordinates
  Offset cameraToScreen(double x, double y, Size screenSize) {
    final previewSize = this.previewSize;
    if (previewSize == null) return Offset(x, y);

    // Account for camera orientation and scaling
    final scaleX = screenSize.width / previewSize.height;
    final scaleY = screenSize.height / previewSize.width;

    return Offset(
      (1 - y) * screenSize.width, // Flip Y for front camera
      x * screenSize.height,
    );
  }
}