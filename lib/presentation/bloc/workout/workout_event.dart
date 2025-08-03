import 'package:equatable/equatable.dart';
import 'package:camera/camera.dart';

abstract class WorkoutEvent extends Equatable {
  const WorkoutEvent();

  @override
  List<Object?> get props => [];
}

class StartWorkoutEvent extends WorkoutEvent {
  const StartWorkoutEvent();
}

class StopWorkoutEvent extends WorkoutEvent {
  const StopWorkoutEvent();
}

class PauseWorkoutEvent extends WorkoutEvent {
  const PauseWorkoutEvent();
}

class ResumeWorkoutEvent extends WorkoutEvent {
  const ResumeWorkoutEvent();
}

class ProcessFrameEvent extends WorkoutEvent {
  final CameraImage image;

  const ProcessFrameEvent(this.image);

  @override
  List<Object?> get props => [image];
}

class ResetWorkoutEvent extends WorkoutEvent {
  const ResetWorkoutEvent();
}

class UpdateTargetRepsEvent extends WorkoutEvent {
  final int targetReps;

  const UpdateTargetRepsEvent(this.targetReps);

  @override
  List<Object?> get props => [targetReps];
}

class UpdateTargetSetsEvent extends WorkoutEvent {
  final int targetSets;

  const UpdateTargetSetsEvent(this.targetSets);

  @override
  List<Object?> get props => [targetSets];
}