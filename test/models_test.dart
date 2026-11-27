import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy/features/debts/models/debts_model.dart';
import 'package:masrofy/features/expenses/models/expense_entry_model.dart';
import 'package:masrofy/features/goals/models/goal_model.dart';
import 'package:masrofy/features/income/data/income_entry_model.dart';

void main() {
  final date = DateTime(2026, 11, 27, 10, 30);

  group('IncomeEntryModel', () {
    test('fromMap accepts num month and year and a timestamp date', () {
      final model = IncomeEntryModel.fromMap('id-1', {
        'title': 'راتب',
        'description': 'شهر نوفمبر',
        'amount': 1500,
        'month': 11.0,
        'year': 2026.0,
        'category': 'salary',
        'date': Timestamp.fromDate(date),
      });

      expect(model.id, 'id-1');
      expect(model.month, 11);
      expect(model.year, 2026);
      expect(model.amount, 1500);
      expect(model.date, date);
      expect(model.monthYear, '2026-11');
    });

    test('fromMap falls back when fields are missing', () {
      final now = DateTime.now();
      final model = IncomeEntryModel.fromMap('id-2', {
        'date': date.toIso8601String(),
      });

      expect(model.title, '');
      expect(model.description, '');
      expect(model.amount, 0);
      expect(model.category, 'other');
      expect(model.month, date.month);
      expect(model.year, date.year);
      expect(model.date, isNotNull);

      final withoutDate = IncomeEntryModel.fromMap('id-3', {});
      expect(withoutDate.month, now.month);
      expect(withoutDate.year, now.year);
      expect(withoutDate.date, isNull);
    });

    test('toMap writes a timestamp from the effective date', () {
      final model = IncomeEntryModel(
        id: 'id-1',
        title: 'راتب',
        description: '',
        amount: 10,
        month: 11,
        year: 2026,
        category: 'salary',
        date: date,
      );

      final map = model.toMap();
      expect(map['title'], 'راتب');
      expect(map['amount'], 10);
      expect(map['month'], 11);
      expect((map['date'] as Timestamp).toDate(), date);
      expect(map.containsKey('id'), isFalse);
    });
  });

  group('ExpenseEntryModel', () {
    test('fromMap uses numeric fields and millisecond dates', () {
      final model = ExpenseEntryModel.fromMap('ex-1', {
        'title': 'قهوة',
        'amount': 25.5,
        'month': 3.0,
        'year': 2024.0,
        'category': 'food',
        'date': date.millisecondsSinceEpoch,
      });

      expect(model.amount, 25.5);
      expect(model.month, 3);
      expect(model.year, 2024);
      expect(
        model.date,
        DateTime.fromMillisecondsSinceEpoch(date.millisecondsSinceEpoch),
      );
      expect(model.monthYear, '2024-03');
    });

    test('missing date falls back to now for month and year', () {
      final before = DateTime.now();
      final model = ExpenseEntryModel.fromMap('ex-2', {});
      final after = DateTime.now();

      expect(model.title, '');
      expect(model.category, 'other');
      expect(model.amount, 0);
      expect(
        !model.date.isBefore(before) && !model.date.isAfter(after),
        isTrue,
      );
    });
  });

  group('GoalModel', () {
    test('progress and completion stay inside 0 to 1', () {
      final goal = GoalModel.fromMap('g-1', {
        'title': 'سيارة',
        'current': 250.0,
        'target': 1000,
        'date': Timestamp.fromDate(date),
      });

      expect(goal.progress, 0.25);
      expect(goal.percentage, 25);
      expect(goal.isActive, isTrue);

      final done = GoalModel(
        id: 'g-2',
        title: 'تم',
        current: 1200,
        target: 1000,
        date: date,
      );
      expect(done.progress, 1);
      expect(done.isActive, isFalse);

      expect(
        () => GoalModel(id: 'g-3', title: 'صفر', current: 0, target: 0),
        throwsArgumentError,
      );
      expect(
        () => GoalModel(
          id: 'g-4',
          title: 'غير صالح',
          current: 0,
          target: double.infinity,
        ),
        throwsArgumentError,
      );
    });
  });

  group('DebtModel', () {
    test('remaining amount never goes below zero', () {
      final debt = DebtModel.fromMap('d-1', {
        'title': 'قرض',
        'creditor': 'بنك',
        'totalAmount': 1000,
        'paidAmount': 400.5,
        'date': date.millisecondsSinceEpoch,
      });

      expect(debt.remainingAmount, 599.5);
      expect(debt.percentage, 40);
      expect(debt.isPaid, isFalse);

      final overpaid = DebtModel(
        id: 'd-2',
        title: 'زيادة',
        creditor: 'صديق',
        totalAmount: 100,
        paidAmount: 150,
      );
      expect(overpaid.remainingAmount, 0);
      expect(overpaid.progress, 1);
      expect(overpaid.isPaid, isTrue);
    });
  });
}
