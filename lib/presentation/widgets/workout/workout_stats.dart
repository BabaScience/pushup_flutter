import 'package:flutter/material.dart';
import '../../bloc/workout/workout_state.dart';
import '../../../core/constants/pushup_states.dart';

class WorkoutStats extends StatelessWidget {
  final WorkoutState state;

  const WorkoutStats({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (state is WorkoutActive) {
      return _buildActiveStats(state as WorkoutActive);
    } else if (state is WorkoutPaused) {
      return _buildActiveStats((state as WorkoutPaused).workoutState);
    } else {
      return _buildInitialStats();
    }
  }

  Widget _buildActiveStats(WorkoutActive activeState) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Rep Counter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatCard(
                'Reps',
                '${activeState.repCount}',
                '/ ${activeState.targetReps}',
              ),
              _buildStatCard(
                'Set',
                '${activeState.currentSet}',
                '/ ${activeState.targetSets}',
              ),
              _buildStatCard(
                'Time',
                _formatDuration(activeState.sessionDuration),
                '',
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Progress Bar
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Set ${activeState.currentSet} Progress',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${(activeState.progress * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: activeState.progress,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getProgressColor(activeState.progress),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Form Score and State
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Form Score',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${(activeState.formScore * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: _getFormScoreColor(activeState.formScore),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Status',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    activeState.currentState.name,
                    style: TextStyle(
                      color: _getStateColor(activeState.currentState),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // Feedback
          if (activeState.feedback != null)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              width: double.infinity,
              child: Text(
                activeState.feedback!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.orange,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInitialStats() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Ready to Start!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Position yourself in front of the camera and tap Start',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, String suffix) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            text: value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            children: [
              if (suffix.isNotEmpty)
                TextSpan(
                  text: suffix,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getProgressColor(double progress) {
    if (progress < 0.3) return Colors.red;
    if (progress < 0.7) return Colors.orange;
    return Colors.green;
  }

  Color _getFormScoreColor(double score) {
    if (score < 0.5) return Colors.red;
    if (score < 0.8) return Colors.orange;
    return Colors.green;
  }

  Color _getStateColor(PushupState state) {
    switch (state) {
      case PushupState.ready:
        return Colors.blue;
      case PushupState.detecting:
        return Colors.yellow;
      case PushupState.descending:
        return Colors.orange;
      case PushupState.bottom:
        return Colors.red;
      case PushupState.ascending:
        return Colors.green;
      case PushupState.complete:
        return Colors.purple;
      default:
        return Colors.white;
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }
}