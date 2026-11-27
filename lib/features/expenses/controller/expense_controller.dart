import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masrofy/core/service/firebase_service.dart';
import 'package:masrofy/features/expenses/models/expense_entry_model.dart';
import 'package:masrofy/features/expenses/repository/expense_repo.dart';

class ExpenseController extends AsyncNotifier<List<ExpenseEntryModel>> {
  @override
  FutureOr<List<ExpenseEntryModel>> build() {
    final uid = ref.watch(authUserIdProvider);
    if (uid == null) return [];
    return _getExpenses();
  }

  ExpenseRepository get _repository => ref.read(expenseRepositoryProvider);

  Future<List<ExpenseEntryModel>> _getExpenses() async {
    return _repository.getExpenseEntries();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_getExpenses);
  }

  Future<void> addExpense(ExpenseEntryModel expense) async {
    await _runMutation(() => _repository.addExpense(expense));
  }

  Future<void> updateEntry(ExpenseEntryModel expense) async {
    await _runMutation(() => _repository.updateExpense(expense));
  }

  Future<void> deleteEntry(String id) async {
    await _runMutation(() => _repository.deleteExpense(id));
  }

  Future<void> _runMutation(Future<void> Function() mutation) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      await mutation();
      return _getExpenses();
    });
    state = result;
    if (result.hasError) {
      Error.throwWithStackTrace(result.error!, result.stackTrace!);
    }
  }
}

final expenseControllerProvider =
    AsyncNotifierProvider<ExpenseController, List<ExpenseEntryModel>>(
      ExpenseController.new,
    );
