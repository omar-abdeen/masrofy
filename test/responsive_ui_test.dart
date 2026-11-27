import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_theme.dart';
import 'package:masrofy/core/widgets/custom_app_bar.dart';
import 'package:masrofy/core/widgets/date_group_helper.dart';
import 'package:masrofy/features/debts/models/debts_model.dart';
import 'package:masrofy/features/debts/view/pages/widgets/debt_card.dart';
import 'package:masrofy/features/debts/view/pages/widgets/debts_form.dart';
import 'package:masrofy/features/debts/view/pages/widgets/debts_summery_card.dart';
import 'package:masrofy/features/expenses/view/widgets/add_expense.dart';
import 'package:masrofy/features/expenses/view/widgets/months_list.dart';
import 'package:masrofy/features/goals/models/goal_model.dart';
import 'package:masrofy/features/goals/view/widgets/goal_card.dart';
import 'package:masrofy/features/goals/view/widgets/goal_form.dart';
import 'package:masrofy/features/goals/view/widgets/summery_card.dart';
import 'package:masrofy/features/home/view/widgets/quick_tools.dart';
import 'package:masrofy/features/income/data/income_entry_model.dart';
import 'package:masrofy/features/income/view/widgets/add_income_sheet.dart';
import 'package:masrofy/features/income/view/widgets/income_entry_card.dart';
import 'package:masrofy/features/income/view/widgets/income_summary_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapTestWidget(Widget child, {Size screenSize = const Size(320, 640)}) {
  return ProviderScope(
    child: EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: Builder(
        builder: (context) {
          return ScreenUtilInit(
            designSize: const Size(360, 690),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, _) {
              return MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                theme: AppTheme.light,
                home: MediaQuery(
                  data: MediaQueryData(
                    size: screenSize,
                    textScaler: const TextScaler.linear(1.4),
                  ),
                  child: Scaffold(
                    body: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: child,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets(
    'List cards and summary widgets do not overflow on narrow screen with large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrapTestWidget(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomAppBar(
                title: 'عنوان طويل جداً للتجربة على الشاشات الصغيرة جداً',
                onAddPressed: () {},
              ),
              const SizedBox(height: 12),
              GoalCard(
                goal: GoalModel(
                  id: '1',
                  title: 'هدف ادخار طويل جداً جداً لشراء سيارة جديدة للعائلة',
                  current: 125000,
                  target: 500000,
                  date: DateTime(2026, 11, 27, 10, 30),
                ),
                icon: Icons.savings_rounded,
                color: AppColors.purple,
              ),
              const SizedBox(height: 12),
              DebtCard(
                debt: DebtModel(
                  id: '1',
                  title:
                      'قرض شخصي طويل جداً لتجربة الالتفاف ومنع الخروج من الكارت',
                  creditor: 'اسم دائن طويل جداً بنك مصر فرع المعادي الرئيسي',
                  totalAmount: 250000,
                  paidAmount: 75000,
                  date: DateTime(2026, 11, 27, 10, 30),
                ),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              IncomeEntryCard(
                entry: IncomeEntryModel(
                  id: '1',
                  title: 'راتب شهري ومكافآت إضافية طويلة جداً لتجربة الواجهة',
                  description:
                      'وصف طويل جداً للدخل الشهري من العمل الحر والاستثمارات',
                  amount: 1250000,
                  month: 11,
                  year: 2026,
                  category: 'salary',
                  date: DateTime(2026, 11, 27, 10, 30),
                ),
                onTap: () {},
              ),
              const SizedBox(height: 12),
              const GoalsSummaryCard(total: '12', achieved: '5'),
              const SizedBox(height: 12),
              const DebtsSummaryCard(
                totalRemaining: 1250000,
                paidPercentage: 45,
              ),
              const SizedBox(height: 12),
              const IncomeSummaryCard(
                totalIncome: 1250000,
                entryCount: 15,
                monthLabel: 'نوفمبر 2026',
              ),
              const SizedBox(height: 12),
              MonthSelector(
                monthYearKeys: const ['2026-11', '2026-10', '2026-09'],
                selectedMonth: 11,
                selectedYear: 2026,
                activeColor: AppColors.expense,
                onMonthSelected: (_, _) {},
              ),
              const SizedBox(height: 12),
              DateFilterBar(
                selectedDate: DateTime(2026, 11, 27),
                accentColor: AppColors.expense,
                onDateChanged: (_) {},
              ),
              const SizedBox(height: 12),
              const QuickTools(),
              Builder(
                builder: (context) => Column(
                  children: [
                    TextButton(
                      onPressed: () => AddExpenseBottomSheet.show(context),
                      child: const Text('Open expense'),
                    ),
                    TextButton(
                      onPressed: () => AddIncomeBottomSheet.show(context),
                      child: const Text('Open income'),
                    ),
                    TextButton(
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        builder: (_) => const GoalForm(
                          isEditing: false,
                          initialTitle: '',
                          initialCurrent: '',
                          initialTarget: '',
                          onDelete: null,
                          onSave: _ignoreGoalFormSave,
                        ),
                      ),
                      child: const Text('Open goal'),
                    ),
                    TextButton(
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        builder: (_) => const DebtFormSheet(
                          isDark: false,
                          isEditing: false,
                          initialTitle: '',
                          initialCreditor: '',
                          initialTotal: '',
                          initialPaid: '',
                          onDelete: null,
                          onSave: _ignoreDebtFormSave,
                        ),
                      ),
                      child: const Text('Open debt'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      for (final label in [
        'Open expense',
        'Open income',
        'Open goal',
        'Open debt',
      ]) {
        final button = find.text(label);
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        tester.state<NavigatorState>(find.byType(Navigator).last).pop();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );
}

void _ignoreGoalFormSave(String title, String current, String target) {}

void _ignoreDebtFormSave(
  String title,
  String creditor,
  String total,
  String paid,
) {}
