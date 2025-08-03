import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/pushup_state_machine.dart';
import '../../../data/datasources/ml/pose_detector.dart';
import '../../../data/models/workout_session.dart';
import '../../../core/constants/pushup_states.dart';
import 'workout_event.dart';
import 'workout_state.dart';

class WorkoutBloc extends Bloc<WorkoutEvent, WorkoutState> {
  final PoseDetector _poseDetector;
  final PushupStateMachine _stateMachine;
  
  // Session tracking
  DateTime? _sessionStartTime;
  Timer? _sessionTimer;
  Duration _sessionDuration = Duration.zero;
  List<double> _formScores = [];
  
  // Workout configuration
  int _targetReps = 10;
  int _targetSets = 3;
  int _currentSet = 1;
  
  WorkoutBloc({
    required PoseDetector poseDetector,
    required PushupStateMachine stateMachine,
  })  : _poseDetector = poseDetector,
        _stateMachine = stateMachine,
        super(const WorkoutInitial()) {
    on<StartWorkoutEvent>(_onStartWorkout);
    on<StopWorkoutEvent>(_onStopWorkout);
    on<PauseWorkoutEvent>(_onPauseWorkout);
    on<ResumeWorkoutEvent>(_onResumeWorkout);
    on<ProcessFrameEvent>(_onProcessFrame);
    on<ResetWorkoutEvent>(_onResetWorkout);
    on<UpdateTargetRepsEvent>(_onUpdateTargetReps);
    on<UpdateTargetSetsEvent>(_onUpdateTargetSets);
  }

  void _onStartWorkout(StartWorkoutEvent event, Emitter<WorkoutState> emit) async {
    try {
      emit(const WorkoutLoading());
      
      // Initialize pose detector if not already done
      if (!_poseDetector.isInitialized) {
        await _poseDetector.initialize();
      }

      // Reset state machine
      _stateMachine.reset();
      
      // Start session tracking
      _sessionStartTime = DateTime.now();
      _sessionDuration = Duration.zero;
      _formScores.clear();
      _currentSet = 1;
      
      // Start session timer
      _sessionTimer?.cancel();
      _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _sessionDuration = DateTime.now().difference(_sessionStartTime!);
      });

      emit(WorkoutActive(
        repCount: 0,
        currentSet: _currentSet,
        targetReps: _targetReps,
        targetSets: _targetSets,
        currentState: PushupState.initial,
        formScore: 0.0,
        poseKeypoints: [],
        sessionDuration: _sessionDuration,
      ));
    } catch (e) {
      emit(WorkoutError('Failed to start workout: $e'));
    }
  }

  void _onStopWorkout(StopWorkoutEvent event, Emitter<WorkoutState> emit) async {
    _sessionTimer?.cancel();
    
    if (state is WorkoutActive) {
      final activeState = state as WorkoutActive;
      
      // Calculate final statistics
      final averageFormScore = _formScores.isNotEmpty 
          ? _formScores.reduce((a, b) => a + b) / _formScores.length 
          : 0.0;

      // Create workout session (you would save this to database)
      final session = WorkoutSessionModel(
        startTime: _sessionStartTime!,
        endTime: DateTime.now(),
        totalReps: activeState.repCount,
        totalSets: activeState.currentSet,
        durationSeconds: _sessionDuration.inSeconds,
        averageFormScore: averageFormScore,
        createdAt: _sessionStartTime!,
        updatedAt: DateTime.now(),
      );

      emit(WorkoutCompleted(
        totalReps: activeState.repCount,
        totalSets: activeState.currentSet,
        totalDuration: _sessionDuration,
        averageFormScore: averageFormScore,
        sessionId: session.id ?? 0,
      ));
    }
  }

  void _onPauseWorkout(PauseWorkoutEvent event, Emitter<WorkoutState> emit) {
    if (state is WorkoutActive) {
      _sessionTimer?.cancel();
      emit(WorkoutPaused(state as WorkoutActive));
    }
  }

  void _onResumeWorkout(ResumeWorkoutEvent event, Emitter<WorkoutState> emit) {
    if (state is WorkoutPaused) {
      final pausedState = state as WorkoutPaused;
      
      // Resume session timer
      _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _sessionDuration = DateTime.now().difference(_sessionStartTime!);
      });
      
      emit(pausedState.workoutState);
    }
  }

  void _onProcessFrame(ProcessFrameEvent event, Emitter<WorkoutState> emit) async {
    if (state is! WorkoutActive) return;
    
    final currentState = state as WorkoutActive;
    if (currentState.isPaused) return;

    try {
      // Detect pose from camera frame
      final keypoints = await _poseDetector.detectPose(event.image);
      
      // Process through state machine
      final result = _stateMachine.processFrame(keypoints);
      
      // Track form scores
      if (result.formScore > 0) {
        _formScores.add(result.formScore);
      }
      
      // Check for rep completion
      var newRepCount = currentState.repCount;
      var newCurrentSet = currentState.currentSet;
      
      if (result.repCount > currentState.repCount) {
        newRepCount = result.repCount;
        
        // Check if set is completed
        if (newRepCount >= _targetReps) {
          newCurrentSet++;
          newRepCount = 0;
          _stateMachine.reset(); // Reset for next set
          
          // Check if workout is completed
          if (newCurrentSet > _targetSets) {
            add(const StopWorkoutEvent());
            return;
          }
        }
      }

      // Update UI state
      emit(currentState.copyWith(
        repCount: newRepCount,
        currentSet: newCurrentSet,
        currentState: result.state,
        formScore: result.formScore,
        feedback: result.feedback,
        poseKeypoints: keypoints,
        sessionDuration: _sessionDuration,
      ));
    } catch (e) {
      emit(WorkoutError('Frame processing error: $e'));
    }
  }

  void _onResetWorkout(ResetWorkoutEvent event, Emitter<WorkoutState> emit) {
    _sessionTimer?.cancel();
    _stateMachine.reset();
    _formScores.clear();
    _sessionDuration = Duration.zero;
    _currentSet = 1;
    
    emit(const WorkoutInitial());
  }

  void _onUpdateTargetReps(UpdateTargetRepsEvent event, Emitter<WorkoutState> emit) {
    _targetReps = event.targetReps;
    
    if (state is WorkoutActive) {
      final currentState = state as WorkoutActive;
      emit(currentState.copyWith(targetReps: _targetReps));
    }
  }

  void _onUpdateTargetSets(UpdateTargetSetsEvent event, Emitter<WorkoutState> emit) {
    _targetSets = event.targetSets;
    
    if (state is WorkoutActive) {
      final currentState = state as WorkoutActive;
      emit(currentState.copyWith(targetSets: _targetSets));
    }
  }

  @override
  Future<void> close() {
    _sessionTimer?.cancel();
    return super.close();
  }
}