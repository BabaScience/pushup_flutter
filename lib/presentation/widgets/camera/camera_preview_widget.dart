import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../../services/camera_service.dart';

class CameraPreviewWidget extends StatelessWidget {
  const CameraPreviewWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cameraService = CameraService.instance;
    
    if (!cameraService.isInitialized || cameraService.controller == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final controller = cameraService.controller!;
    final size = MediaQuery.of(context).size;
    
    // Calculate the scale to fit the camera preview
    var scale = size.aspectRatio * controller.value.aspectRatio;
    if (scale < 1) scale = 1 / scale;

    return ClipRect(
      child: Transform.scale(
        scale: scale,
        child: Center(
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}