import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy/core/service/firebase_service.dart';
import 'package:masrofy/features/expenses/controller/expense_controller.dart';
import 'package:masrofy/features/expenses/models/expense_entry_model.dart';
import 'package:masrofy/features/expenses/repository/expense_repo.dart';

class _ExpenseRepositoryFake implements ExpenseRepository {
  bool failNextLoad = false;

  @override
  Future<void> addExpense(ExpenseEntryModel expense) async {
    failNextLoad = true;
  }

  @override
  Future<void> deleteExpense(String id) async {}

  @override
  Future<List<ExpenseEntryModel>> getExpenseEntries() async {
    if (failNextLoad) {
      failNextLoad = false;
      throw StateError('Could not reload expenses');
    }
    return [];
  }

  @override
  Future<void> updateExpense(ExpenseEntryModel expense) async {}
}

void main() {
  test(
    'expense mutation exposes loading and records a reload failure',
    () async {
      final repository = _ExpenseRepositoryFake();
      final container = ProviderContainer(
        overrides: [
          authUserIdProvider.overrideWithValue('user-1'),
          expenseRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(expenseControllerProvider.future);
      final mutation = container
          .read(expenseControllerProvider.notifier)
          .addExpense(
            ExpenseEntryModel(
              id: '',
              title: 'قهوة',
              description: '',
              amount: 25,
              date: DateTime(2026, 11, 27),
              month: 11,
              year: 2026,
              category: 'food',
            ),
          );

      expect(container.read(expenseControllerProvider).isLoading, isTrue);
      await expectLater(mutation, throwsA(isA<StateError>()));
      expect(container.read(expenseControllerProvider).hasError, isTrue);
    },
  );
}
