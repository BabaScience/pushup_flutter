import 'package:flutter/material.dart';
import '../../bloc/workout/workout_state.dart';

class WorkoutControls extends StatelessWidget {
  final WorkoutState state;
  final VoidCallback onStartPressed;
  final VoidCallback onStopPressed;
  final VoidCallback onPausePressed;
  final VoidCallback onResumePressed;
  final VoidCallback onResetPressed;

  const WorkoutControls({
    Key? key,
    required this.state,
    required this.onStartPressed,
    required this.onStopPressed,
    required this.onPausePressed,
    required this.onResumePressed,
    required this.onResetPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (state is WorkoutInitial || state is WorkoutCompleted) ...[
          _buildControlButton(
            icon: Icons.play_arrow,
            label: 'Start',
            onPressed: onStartPressed,
            color: Colors.green,
          ),
        ] else if (state is WorkoutActive) ...[
          _buildControlButton(
            icon: Icons.pause,
            label: 'Pause',
            onPressed: onPausePressed,
            color: Colors.orange,
          ),
          _buildControlButton(
            icon: Icons.stop,
            label: 'Stop',
            onPressed: onStopPressed,
            color: Colors.red,
          ),
        ] else if (state is WorkoutPaused) ...[
          _buildControlButton(
            icon: Icons.play_arrow,
            label: 'Resume',
            onPressed: onResumePressed,
            color: Colors.green,
          ),
          _buildControlButton(
            icon: Icons.stop,
            label: 'Stop',
            onPressed: onStopPressed,
            color: Colors.red,
          ),
        ],
        
        // Reset button (always available except during loading)
        if (state is! WorkoutLoading)
          _buildControlButton(
            icon: Icons.refresh,
            label: 'Reset',
            onPressed: onResetPressed,
            color: Colors.grey,
          ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(20),
          ),
          child: Icon(
            icon,
            size: 30,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}