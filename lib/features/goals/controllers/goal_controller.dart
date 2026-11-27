import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masrofy/core/service/firebase_service.dart';
import 'package:masrofy/features/goals/models/goal_model.dart';
import 'package:masrofy/features/goals/repository/goal_repository.dart';

class GoalsController extends AsyncNotifier<List<GoalModel>> {
  @override
  FutureOr<List<GoalModel>> build() {
    final uid = ref.watch(authUserIdProvider);
    if (uid == null) return [];
    return _getGoals();
  }

  GoalRepository get goalsRepo => ref.read(goalRepositoryProvider);

  Future<List<GoalModel>> _getGoals() {
    return goalsRepo.getGoals();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_getGoals);
  }

  Future<void> addGoal(GoalModel goal) async {
    await _runMutation(() => goalsRepo.addGoal(goal));
  }

  Future<void> deleteGoal(String id) async {
    await _runMutation(() => goalsRepo.deleteGoal(id));
  }

  Future<void> updateGoal(GoalModel goal) async {
    await _runMutation(() => goalsRepo.updateGoal(goal));
  }

  Future<void> _runMutation(Future<void> Function() mutation) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      await mutation();
      return _getGoals();
    });
    state = result;
    if (result.hasError) {
      Error.throwWithStackTrace(result.error!, result.stackTrace!);
    }
  }
}

final goalsControllerProvider =
    AsyncNotifierProvider<GoalsController, List<GoalModel>>(
      GoalsController.new,
    );
