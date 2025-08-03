# TensorFlow Lite Models

This directory should contain the pose detection model for the PushUp Pro app.

## Required Model

Place the following model file here:
- `movenet_thunder.tflite` - MoveNet Thunder pose detection model

## How to get the model

1. Download from TensorFlow Hub: https://tfhub.dev/google/lite-model/movenet/singlepose/thunder/tflite/float16/4
2. Rename the downloaded file to `movenet_thunder.tflite`
3. Place it in this directory

## Alternative Models

You can also use:
- `movenet_lightning.tflite` (faster but less accurate)

Make sure to update the model path in `lib/core/constants/app_constants.dart` if using a different model name.