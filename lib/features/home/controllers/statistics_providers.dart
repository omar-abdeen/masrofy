import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masrofy/features/debts/controller/debts_controller.dart';
import 'package:masrofy/features/expenses/controller/expense_controller.dart';
import 'package:masrofy/features/goals/controllers/goal_controller.dart';
import 'package:masrofy/features/goals/models/progress_goals.dart';
import 'package:masrofy/features/income/controller/income_controller.dart';

final thisMonthIncomeProvider = Provider<AsyncValue<double>>((ref) {
  final incomeProvider = ref.watch(incomeControllerProvider);
  final currentMonth = DateTime.now().month;
  final currentYear = DateTime.now().year;
  return incomeProvider.whenData(
    (incomes) => incomes
        .where((e) => e.month == currentMonth && e.year == currentYear)
        .fold(0, (sum, e) => sum + e.amount),
  );
});

final thisMonthExpenseProvider = Provider<AsyncValue<double>>((ref) {
  final expenseProvider = ref.watch(expenseControllerProvider);
  final currentMonth = DateTime.now().month;
  final currentYear = DateTime.now().year;

  return expenseProvider.whenData(
    (expenses) => expenses
        .where((e) => e.month == currentMonth && e.year == currentYear)
        .fold(0, (sum, e) => sum + e.amount),
  );
});

final thisMonthBalanceProvider = Provider<AsyncValue<double>>((ref) {
  final income = ref.watch(thisMonthIncomeProvider);
  final expense = ref.watch(thisMonthExpenseProvider);
  if (income.hasError) {
    return AsyncValue.error(income.error!, income.stackTrace!);
  }
  if (expense.hasError) {
    return AsyncValue.error(expense.error!, expense.stackTrace!);
  }
  if (income.isLoading || expense.isLoading) {
    return const AsyncValue.loading();
  }
  return AsyncValue.data(income.requireValue - expense.requireValue);
});

final todayExpenseProvider = Provider<AsyncValue<double>>((ref) {
  final expenseProvider = ref.watch(expenseControllerProvider);
  final today = DateTime.now().day;
  final currentMonth = DateTime.now().month;
  final currentYear = DateTime.now().year;

  return expenseProvider.whenData(
    (expenses) => expenses
        .where(
          (e) =>
              e.month == currentMonth &&
              e.year == currentYear &&
              e.date.day == today,
        )
        .fold(0, (sum, e) => sum + e.amount),
  );
});

final unpaidDebtsProvider = Provider<AsyncValue<double>>((ref) {
  final debtsProvider = ref.watch(debtsControllerProvider);
  return debtsProvider.whenData(
    (debts) => debts
        .where((d) => !d.isPaid)
        .fold(0, (sum, d) => sum + d.remainingAmount),
  );
});

final goalsProgressProvider = Provider<AsyncValue<GoalsProgress>>((ref) {
  final goalsProvider = ref.watch(goalsControllerProvider);
  return goalsProvider.whenData((goals) {
    final total = goals.length;
    final completed = goals.where((goal) => !goal.isActive).length;
    return GoalsProgress(completed: completed, total: total);
  });
});

final isHomeSummaryLoadingProvider = Provider<bool>((ref) {
  final incomeLoading = ref.watch(incomeControllerProvider).isLoading;
  final expenseLoading = ref.watch(expenseControllerProvider).isLoading;
  return incomeLoading || expenseLoading;
});
