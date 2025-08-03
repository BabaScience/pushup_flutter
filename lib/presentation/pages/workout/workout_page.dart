import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import '../../bloc/workout/workout_bloc.dart';
import '../../bloc/workout/workout_event.dart';
import '../../bloc/workout/workout_state.dart';
import '../../widgets/camera/camera_preview_widget.dart';
import '../../widgets/workout/workout_controls.dart';
import '../../widgets/workout/workout_stats.dart';
import '../../widgets/workout/pose_overlay.dart';

import '../../../services/camera_service.dart';

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({Key? key}) : super(key: key);

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final CameraService _cameraService = CameraService.instance;
  
  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraService.initialize();
      setState(() {});
    } catch (e) {
      _showError('Failed to initialize camera: $e');
    }
  }

  @override
  void dispose() {
    _cameraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('PushUp Pro'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Navigate to settings
            },
          ),
        ],
      ),
      body: BlocConsumer<WorkoutBloc, WorkoutState>(
        listener: (context, state) {
          if (state is WorkoutError) {
            _showError(state.message);
          } else if (state is WorkoutCompleted) {
            _showWorkoutCompleted(state);
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              // Camera Preview
              if (_cameraService.isInitialized)
                const Positioned.fill(
                  child: CameraPreviewWidget(),
                ),
              
              // Pose Overlay
              if (state is WorkoutActive)
                Positioned.fill(
                  child: PoseOverlay(
                    keypoints: state.poseKeypoints,
                    screenSize: MediaQuery.of(context).size,
                  ),
                ),
              
              // Top Stats
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: WorkoutStats(state: state),
                ),
              ),
              
              // Bottom Controls
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: WorkoutControls(
                    state: state,
                    onStartPressed: () => _startWorkout(),
                    onStopPressed: () => _stopWorkout(),
                    onPausePressed: () => _pauseWorkout(),
                    onResumePressed: () => _resumeWorkout(),
                    onResetPressed: () => _resetWorkout(),
                  ),
                ),
              ),
              
              // Loading Overlay
              if (state is WorkoutLoading)
                Container(
                  color: Colors.black54,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _startWorkout() {
    context.read<WorkoutBloc>().add(const StartWorkoutEvent());
    
    // Start processing camera frames
    _cameraService.frameStream?.listen((CameraImage image) {
      context.read<WorkoutBloc>().add(ProcessFrameEvent(image));
    });
    
    _cameraService.startPreview();
  }

  void _stopWorkout() {
    context.read<WorkoutBloc>().add(const StopWorkoutEvent());
    _cameraService.stopPreview();
  }

  void _pauseWorkout() {
    context.read<WorkoutBloc>().add(const PauseWorkoutEvent());
    _cameraService.stopPreview();
  }

  void _resumeWorkout() {
    context.read<WorkoutBloc>().add(const ResumeWorkoutEvent());
    _cameraService.startPreview();
  }

  void _resetWorkout() {
    context.read<WorkoutBloc>().add(const ResetWorkoutEvent());
    _cameraService.stopPreview();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showWorkoutCompleted(WorkoutCompleted state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Workout Completed! 🎉'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total Reps: ${state.totalReps}'),
            Text('Sets Completed: ${state.totalSets}'),
            Text('Duration: ${_formatDuration(state.totalDuration)}'),
            Text('Average Form Score: ${(state.averageFormScore * 100).toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetWorkout();
            },
            child: const Text('New Workout'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to history or stats page
            },
            child: const Text('View Stats'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }
}