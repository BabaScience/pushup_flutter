import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/utils/pushup_state_machine.dart';
import '../data/datasources/ml/pose_detector.dart';
import '../presentation/bloc/workout/workout_bloc.dart';
import '../presentation/pages/workout/workout_page.dart';
import 'themes.dart';

class PushUpProApp extends StatelessWidget {
  const PushUpProApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PushUp Pro',
      theme: AppThemes.darkTheme,
      home: BlocProvider(
        create: (context) => WorkoutBloc(
          poseDetector: PoseDetector.instance,
          stateMachine: PushupStateMachine(),
        ),
        child: const WorkoutPage(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}