import 'package:equatable/equatable.dart';

class WorkoutSessionModel extends Equatable {
  final int? id;
  final DateTime startTime;
  final DateTime? endTime;
  final int totalReps;
  final int totalSets;
  final int durationSeconds;
  final double averageFormScore;
  final int caloriesBurned;
  final DateTime createdAt;
  final DateTime updatedAt;

  const WorkoutSessionModel({
    this.id,
    required this.startTime,
    this.endTime,
    this.totalReps = 0,
    this.totalSets = 0,
    this.durationSeconds = 0,
    this.averageFormScore = 0.0,
    this.caloriesBurned = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Check if session is currently active
  bool get isActive => endTime == null;

  /// Get session duration
  Duration get duration => Duration(seconds: durationSeconds);

  /// Calculate reps per minute
  double get repsPerMinute {
    if (durationSeconds == 0) return 0.0;
    return (totalReps * 60) / durationSeconds;
  }

  /// Estimate calories burned (rough calculation)
  int get estimatedCalories {
    // Approximate: 0.5 calories per pushup for average person
    return (totalReps * 0.5).round();
  }

  /// Create a copy with updated values
  WorkoutSessionModel copyWith({
    int? id,
    DateTime? startTime,
    DateTime? endTime,
    int? totalReps,
    int? totalSets,
    int? durationSeconds,
    double? averageFormScore,
    int? caloriesBurned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkoutSessionModel(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalReps: totalReps ?? this.totalReps,
      totalSets: totalSets ?? this.totalSets,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      averageFormScore: averageFormScore ?? this.averageFormScore,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime?.millisecondsSinceEpoch,
      'total_reps': totalReps,
      'total_sets': totalSets,
      'duration_seconds': durationSeconds,
      'average_form_score': averageFormScore,
      'calories_burned': caloriesBurned,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  /// Create from Map (database)
  factory WorkoutSessionModel.fromMap(Map<String, dynamic> map) {
    return WorkoutSessionModel(
      id: map['id']?.toInt(),
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time']),
      endTime: map['end_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['end_time'])
          : null,
      totalReps: map['total_reps']?.toInt() ?? 0,
      totalSets: map['total_sets']?.toInt() ?? 0,
      durationSeconds: map['duration_seconds']?.toInt() ?? 0,
      averageFormScore: map['average_form_score']?.toDouble() ?? 0.0,
      caloriesBurned: map['calories_burned']?.toInt() ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']),
    );
  }

  @override
  List<Object?> get props => [
        id,
        startTime,
        endTime,
        totalReps,
        totalSets,
        durationSeconds,
        averageFormScore,
        caloriesBurned,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'WorkoutSessionModel(id: $id, reps: $totalReps, duration: ${duration.inMinutes}min, score: $averageFormScore)';
  }
}