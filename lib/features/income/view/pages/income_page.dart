import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/constants/data.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/core/widgets/custom_app_bar.dart';
import 'package:masrofy/core/widgets/custom_app_scaffold.dart';
import 'package:masrofy/core/widgets/date_group_helper.dart';
import 'package:masrofy/features/expenses/view/widgets/months_list.dart';
import 'package:masrofy/features/income/controller/income_controller.dart';
import 'package:masrofy/features/income/view/widgets/add_income_sheet.dart';
import 'package:masrofy/features/income/view/widgets/income_entry_card.dart';
import 'package:masrofy/features/income/view/widgets/income_summary_card.dart';

class IncomePage extends ConsumerStatefulWidget {
  const IncomePage({super.key});
  @override
  ConsumerState<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends ConsumerState<IncomePage> {
  int _selMonth = DateTime.now().month;
  int _selYear = DateTime.now().year;
  DateTime? _selectedDate;
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(incomeControllerProvider);
    return AppScaffold(
      isDark: context.isDarkMode,
      child: RefreshIndicator(
        onRefresh: () => ref.read(incomeControllerProvider.notifier).refresh(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomAppBar(
                title: 'income_title'.tr(),
                onAddPressed: () => AddIncomeBottomSheet.show(context),
              ),
              AppSizes.m.verticalSpace,
              state.when(
                loading: () => SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.55,
                  child: const Center(
                    child: CircularProgressIndicator.adaptive(),
                  ),
                ),
                error: (_, _) => SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.55,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'income_load_error'.tr(),
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        AppSizes.m.verticalSpace,
                        FilledButton.icon(
                          onPressed: () => ref
                              .read(incomeControllerProvider.notifier)
                              .refresh(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text('retry'.tr()),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (entries) {
                  final isDark = context.isDarkMode;
                  final filtered = entries.where((e) {
                    if (_selectedDate != null) {
                      return isSameCalendarDay(
                        e.effectiveDate,
                        _selectedDate!,
                      );
                    }
                    return e.month == _selMonth && e.year == _selYear;
                  }).toList();
                  final total = filtered.fold<double>(
                    0,
                    (sum, e) => sum + e.amount,
                  );
                  final keys = {
                    '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}',
                    ...entries.map((e) => e.monthYear),
                  }.toList()..sort((a, b) => b.compareTo(a));
                  final grouped = groupItemsByDate(
                    context,
                    filtered,
                    (e) => e.effectiveDate,
                  );

                  return Column(
                    children: [
                      IncomeSummaryCard(
                        totalIncome: total,
                        entryCount: filtered.length,
                        monthLabel: _selectedDate != null
                            ? DateFormat(
                                'd MMMM yyyy',
                                context.locale.languageCode,
                              ).format(_selectedDate!)
                            : '${months[_selMonth - 1]} $_selYear',
                      ),
                      AppSizes.l.verticalSpace,
                      MonthSelector(
                        monthYearKeys: keys,
                        selectedMonth: _selectedDate == null ? _selMonth : -1,
                        selectedYear: _selYear,
                        activeColor: AppColors.income,
                        onMonthSelected: (m, y) => setState(() {
                          _selMonth = m;
                          _selYear = y;
                          _selectedDate = null;
                        }),
                      ),
                      AppSizes.s.verticalSpace,
                      DateFilterBar(
                        selectedDate: _selectedDate,
                        accentColor: AppColors.income,
                        onDateChanged: (date) => setState(() {
                          _selectedDate = date;
                          if (date != null) {
                            _selMonth = date.month;
                            _selYear = date.year;
                          }
                        }),
                      ),
                      AppSizes.m.verticalSpace,
                      if (filtered.isEmpty)
                        Column(
                          children: [
                            AppSizes.xxl.verticalSpace,
                            Icon(
                              Icons.payments_outlined,
                              size: AppSizes.iconXL,
                              color: AppColors.grey400,
                            ),
                            AppSizes.m.verticalSpace,
                            Text(
                              'income_no_data'.tr(),
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: AppColors.grey500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            AppSizes.m.verticalSpace,
                            FilledButton.icon(
                              onPressed: () =>
                                  AddIncomeBottomSheet.show(context),
                              icon: const Icon(Icons.add_rounded),
                              label: Text('income_add'.tr()),
                            ),
                          ],
                        ).center()
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: grouped.keys.length,
                          itemBuilder: (context, index) {
                            final dateLabel = grouped.keys.elementAt(index);
                            final items = grouped[dateLabel]!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: Text(
                                    dateLabel,
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(
                                          color: isDark
                                              ? AppColors.textSecondaryDark
                                              : AppColors.textSecondaryLight,
                                          fontWeight: FontWeight.bold,
                                        ),
                                    textAlign: TextAlign.start,
                                  ),
                                ),
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: items.length,
                                  separatorBuilder: (_, _) =>
                                      AppSizes.m.verticalSpace,
                                  itemBuilder: (context, idx) =>
                                      IncomeEntryCard(
                                        entry: items[idx],
                                        onTap: () => AddIncomeBottomSheet.show(
                                          context,
                                          entry: items[idx],
                                        ),
                                      ),
                                ),
                              ],
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ],
          ).paddingAll(AppSizes.screenPadding),
        ),
      ),
    );
  }
}

