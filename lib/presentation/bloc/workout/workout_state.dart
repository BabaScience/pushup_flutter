import 'package:equatable/equatable.dart';
import '../../../core/constants/pushup_states.dart';
import '../../../data/models/pose_keypoint.dart';

abstract class WorkoutState extends Equatable {
  const WorkoutState();

  @override
  List<Object?> get props => [];
}

class WorkoutInitial extends WorkoutState {
  const WorkoutInitial();
}

class WorkoutLoading extends WorkoutState {
  const WorkoutLoading();
}

class WorkoutReady extends WorkoutState {
  const WorkoutReady();
}

class WorkoutActive extends WorkoutState {
  final int repCount;
  final int currentSet;
  final int targetReps;
  final int targetSets;
  final PushupState currentState;
  final double formScore;
  final String? feedback;
  final List<PoseKeypointModel> poseKeypoints;
  final Duration sessionDuration;
  final bool isPaused;

  const WorkoutActive({
    required this.repCount,
    required this.currentSet,
    required this.targetReps,
    required this.targetSets,
    required this.currentState,
    required this.formScore,
    this.feedback,
    required this.poseKeypoints,
    required this.sessionDuration,
    this.isPaused = false,
  });

  @override
  List<Object?> get props => [
        repCount,
        currentSet,
        targetReps,
        targetSets,
        currentState,
        formScore,
        feedback,
        poseKeypoints,
        sessionDuration,
        isPaused,
      ];

  WorkoutActive copyWith({
    int? repCount,
    int? currentSet,
    int? targetReps,
    int? targetSets,
    PushupState? currentState,
    double? formScore,
    String? feedback,
    List<PoseKeypointModel>? poseKeypoints,
    Duration? sessionDuration,
    bool? isPaused,
  }) {
    return WorkoutActive(
      repCount: repCount ?? this.repCount,
      currentSet: currentSet ?? this.currentSet,
      targetReps: targetReps ?? this.targetReps,
      targetSets: targetSets ?? this.targetSets,
      currentState: currentState ?? this.currentState,
      formScore: formScore ?? this.formScore,
      feedback: feedback ?? this.feedback,
      poseKeypoints: poseKeypoints ?? this.poseKeypoints,
      sessionDuration: sessionDuration ?? this.sessionDuration,
      isPaused: isPaused ?? this.isPaused,
    );
  }

  bool get isCompleted => currentSet >= targetSets;
  bool get isSetCompleted => repCount >= targetReps;
  double get progress => repCount / targetReps;
  double get overallProgress => 
    (currentSet - 1 + progress) / targetSets;
}

class WorkoutPaused extends WorkoutState {
  final WorkoutActive workoutState;

  const WorkoutPaused(this.workoutState);

  @override
  List<Object?> get props => [workoutState];
}

class WorkoutCompleted extends WorkoutState {
  final int totalReps;
  final int totalSets;
  final Duration totalDuration;
  final double averageFormScore;
  final int sessionId;

  const WorkoutCompleted({
    required this.totalReps,
    required this.totalSets,
    required this.totalDuration,
    required this.averageFormScore,
    required this.sessionId,
  });

  @override
  List<Object?> get props => [
        totalReps,
        totalSets,
        totalDuration,
        averageFormScore,
        sessionId,
      ];
}

class WorkoutError extends WorkoutState {
  final String message;

  const WorkoutError(this.message);

  @override
  List<Object?> get props => [message];
}