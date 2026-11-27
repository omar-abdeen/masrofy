import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy/features/debts/controller/debts_controller.dart';
import 'package:masrofy/features/debts/models/debts_model.dart';
import 'package:masrofy/features/expenses/controller/expense_controller.dart';
import 'package:masrofy/features/expenses/models/expense_entry_model.dart';
import 'package:masrofy/features/goals/controllers/goal_controller.dart';
import 'package:masrofy/features/goals/models/goal_model.dart';
import 'package:masrofy/features/home/controllers/statistics_providers.dart';
import 'package:masrofy/features/income/controller/income_controller.dart';
import 'package:masrofy/features/income/data/income_entry_model.dart';

class _FakeIncomeController extends IncomeController {
  _FakeIncomeController(this.items);

  final List<IncomeEntryModel> items;

  @override
  Future<List<IncomeEntryModel>> build() async => items;
}

class _FailingIncomeController extends IncomeController {
  @override
  Future<List<IncomeEntryModel>> build() async {
    throw StateError('User not authenticated');
  }
}

class _FakeExpenseController extends ExpenseController {
  _FakeExpenseController(this.items);

  final List<ExpenseEntryModel> items;

  @override
  Future<List<ExpenseEntryModel>> build() async => items;
}

class _FakeGoalsController extends GoalsController {
  _FakeGoalsController(this.items);

  final List<GoalModel> items;

  @override
  Future<List<GoalModel>> build() async => items;
}

class _FakeDebtsController extends DebtsController {
  _FakeDebtsController(this.items);

  final List<DebtModel> items;

  @override
  Future<List<DebtModel>> build() async => items;
}

void main() {
  final now = DateTime.now();
  final previousMonth = DateTime(now.year, now.month - 1, 15);

  IncomeEntryModel income({
    required String id,
    required double amount,
    required DateTime date,
  }) {
    return IncomeEntryModel(
      id: id,
      title: id,
      description: '',
      amount: amount,
      month: date.month,
      year: date.year,
      category: 'salary',
      date: date,
    );
  }

  ExpenseEntryModel expense({
    required String id,
    required double amount,
    required DateTime date,
  }) {
    return ExpenseEntryModel(
      id: id,
      title: id,
      description: '',
      amount: amount,
      date: date,
      month: date.month,
      year: date.year,
      category: 'food',
    );
  }

  test(
    'month statistics sum only the current month and ignore other months',
    () async {
      final container = ProviderContainer(
        overrides: [
          incomeControllerProvider.overrideWith(
            () => _FakeIncomeController([
              income(id: 'now', amount: 1000, date: now),
              income(id: 'old', amount: 400, date: previousMonth),
            ]),
          ),
          expenseControllerProvider.overrideWith(
            () => _FakeExpenseController([
              expense(id: 'now', amount: 250, date: now),
              expense(id: 'old', amount: 90, date: previousMonth),
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(incomeControllerProvider.future);
      await container.read(expenseControllerProvider.future);

      expect(container.read(thisMonthIncomeProvider).requireValue, 1000);
      expect(container.read(thisMonthExpenseProvider).requireValue, 250);
      expect(container.read(thisMonthBalanceProvider).requireValue, 750);
      expect(container.read(todayExpenseProvider).requireValue, 250);
    },
  );

  test('today expenses ignore another day in the same month', () async {
    final yesterday = now.subtract(const Duration(days: 1));
    final container = ProviderContainer(
      overrides: [
        expenseControllerProvider.overrideWith(
          () => _FakeExpenseController([
            expense(id: 'today', amount: 30, date: now),
            expense(id: 'yesterday', amount: 70, date: yesterday),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(expenseControllerProvider.future);

    expect(container.read(todayExpenseProvider).requireValue, 30);
  });

  test(
    'goal and debt summaries count completion and unpaid remainder',
    () async {
      final container = ProviderContainer(
        overrides: [
          goalsControllerProvider.overrideWith(
            () => _FakeGoalsController([
              GoalModel(id: 'open', title: 'مفتوح', current: 10, target: 100),
              GoalModel(id: 'done', title: 'مكتمل', current: 100, target: 100),
            ]),
          ),
          debtsControllerProvider.overrideWith(
            () => _FakeDebtsController([
              const DebtModel(
                id: 'open',
                title: 'قرض',
                creditor: 'بنك',
                totalAmount: 500,
                paidAmount: 200,
              ),
              const DebtModel(
                id: 'paid',
                title: 'مسدد',
                creditor: 'صديق',
                totalAmount: 80,
                paidAmount: 80,
              ),
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(goalsControllerProvider.future);
      await container.read(debtsControllerProvider.future);

      final progress = container.read(goalsProgressProvider).requireValue;
      expect(progress.total, 2);
      expect(progress.completed, 1);
      expect(container.read(unpaidDebtsProvider).requireValue, 300);
    },
  );

  test('a failed income load remains an error in derived statistics', () async {
    final container = ProviderContainer(
      overrides: [
        incomeControllerProvider.overrideWith(_FailingIncomeController.new),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(incomeControllerProvider.future),
      throwsA(isA<StateError>()),
    );

    expect(container.read(thisMonthIncomeProvider).hasError, isTrue);
    expect(container.read(thisMonthIncomeProvider).error, isA<StateError>());
    expect(container.read(incomeControllerProvider).hasError, isTrue);
  });
}
