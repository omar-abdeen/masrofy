import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/constants/app_assets.dart';
import 'package:masrofy/core/constants/data.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/num_extension.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/core/widgets/custom_app_bar.dart';
import 'package:masrofy/core/widgets/date_group_helper.dart';
import 'package:masrofy/features/expenses/controller/expense_controller.dart';
import 'package:masrofy/features/expenses/models/expense_entry_model.dart';
import 'package:masrofy/features/expenses/models/expense_category.dart';
import 'package:masrofy/features/expenses/view/widgets/add_expense.dart';
import 'package:masrofy/features/expenses/view/widgets/months_list.dart';

class TransactionsTab extends ConsumerStatefulWidget {
  const TransactionsTab({super.key});

  @override
  ConsumerState<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends ConsumerState<TransactionsTab> {
  int _setMonth = DateTime.now().month;
  int _setYear = DateTime.now().year;
  DateTime? _selectedDate;
  String formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate == today) {
      return 'today'.tr();
    } else if (checkDate == yesterday) {
      return 'yesterday'.tr();
    } else {
      return DateFormat(
        'd MMMM yyyy',
        context.locale.languageCode,
      ).format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseController = ref.watch(expenseControllerProvider);
    final isDark = context.isDarkMode;

    return RefreshIndicator(
      onRefresh: () => ref.read(expenseControllerProvider.notifier).refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomAppBar(
              title: 'expenses_title'.tr(),
              showBackButton: false,
              onAddPressed: () => AddExpenseBottomSheet.show(context),
            ).center(),
            AppSizes.m.verticalSpace,

            expenseController.when(
              data: (data) {
                final filterd = data.where((e) {
                  if (_selectedDate != null) {
                    return isSameCalendarDay(e.date, _selectedDate!);
                  }
                  return e.month == _setMonth && e.year == _setYear;
                }).toList();
                filterd.sort((a, b) => b.date.compareTo(a.date));
                final totalExpenses = filterd.fold<double>(
                  0,
                  (sum, e) => sum + e.amount,
                );
                final keys = {
                  '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}',
                  ...data.map((e) => e.monthYear),
                }.toList()..sort((a, b) => b.compareTo(a));

                final Map<String, List<ExpenseEntryModel>> grouped = {};
                for (var entry in filterd) {
                  final label = formatDateLabel(entry.date);
                  if (!grouped.containsKey(label)) {
                    grouped[label] = [];
                  }
                  grouped[label]!.add(entry);
                }

                final monthLabel = _selectedDate != null
                    ? DateFormat(
                        'd MMMM yyyy',
                        context.locale.languageCode,
                      ).format(_selectedDate!)
                    : '${months[_setMonth - 1]} $_setYear';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ExpensesSummaryCard(
                      total: totalExpenses.formatAmount,
                      monthLabel: monthLabel,
                    ),
                    AppSizes.l.verticalSpace,
                    MonthSelector(
                      monthYearKeys: keys,
                      selectedMonth: _selectedDate == null ? _setMonth : -1,
                      selectedYear: _setYear,
                      activeColor: AppColors.expense,
                      onMonthSelected: (m, y) => setState(() {
                        _setMonth = m;
                        _setYear = y;
                        _selectedDate = null;
                      }),
                    ),
                    AppSizes.s.verticalSpace,
                    DateFilterBar(
                      selectedDate: _selectedDate,
                      accentColor: AppColors.expense,
                      onDateChanged: (date) => setState(() {
                        _selectedDate = date;
                        if (date != null) {
                          _setMonth = date.month;
                          _setYear = date.year;
                        }
                      }),
                    ),
                    AppSizes.m.verticalSpace,
                    if (filterd.isEmpty)
                      Column(
                        children: [
                          AppSizes.xxl.verticalSpace,
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: AppSizes.iconXL,
                            color: AppColors.grey400,
                          ),
                          AppSizes.m.verticalSpace,
                          Text(
                            'expenses_no_data'.tr(),
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: AppColors.grey500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          AppSizes.m.verticalSpace,
                          FilledButton.icon(
                            onPressed: () =>
                                AddExpenseBottomSheet.show(context),
                            icon: const Icon(Icons.add_rounded),
                            label: Text('expenses_add'.tr()),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.expense,
                              foregroundColor: Colors.white,
                            ),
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
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.start,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.cardDark
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.rL,
                                  ),
                                  border: Border.all(
                                    color: isDark
                                        ? AppColors.borderDark
                                        : AppColors.borderLight,
                                  ),
                                ),
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: items.length,
                                  separatorBuilder: (context, index) => Divider(
                                    height: 1,
                                    thickness: 0.5,
                                    color: isDark
                                        ? AppColors.dividerDark
                                        : AppColors.dividerLight,
                                  ),
                                  itemBuilder: (context, itemIndex) {
                                    final item = items[itemIndex];
                                    return InkWell(
                                      borderRadius: itemIndex == 0
                                          ? BorderRadius.vertical(
                                              top: Radius.circular(AppSizes.rL),
                                            )
                                          : itemIndex == items.length - 1
                                          ? BorderRadius.vertical(
                                              bottom: Radius.circular(
                                                AppSizes.rL,
                                              ),
                                            )
                                          : BorderRadius.zero,
                                      onTap: () {
                                        AddExpenseBottomSheet.show(
                                          context,
                                          entry: item,
                                        );
                                      },
                                      child: _TransactionItem(
                                        expenseEntryModel: item,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                );
              },
              error: (err, stack) => SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.55,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'expenses_load_error'.tr(),
                        style: context.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      AppSizes.m.verticalSpace,
                      FilledButton.icon(
                        onPressed: () => ref
                            .read(expenseControllerProvider.notifier)
                            .refresh(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text('retry'.tr()),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.55,
                child: const Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
              ),
            ),
          ],
        ).paddingAll(AppSizes.screenPadding),
      ),
    );
  }
}

class _ExpensesSummaryCard extends StatelessWidget {
  final String total;
  final String monthLabel;

  const _ExpensesSummaryCard({required this.total, required this.monthLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: AppSizes.m.allPadding,
      decoration: BoxDecoration(
        gradient: AppColors.walletGradient,
        borderRadius: AppSizes.rXL.radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final imageSize = (constraints.maxWidth * 0.27).clamp(64.0, 112.0);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Text info & Period selector
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'expenses_total'.tr(),
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSizes.xs.verticalSpace,
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            total,
                            style: context.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          AppSizes.s.horizontalSpace,
                          Text(
                            'currency_short'.tr(),
                            style: context.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSizes.m.verticalSpace,
                    // Period selection pill
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: AppSizes.rM.radius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          AppSizes.xs.horizontalSpace,
                          Flexible(
                            child: Text(
                              monthLabel,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Illustration image
              AppSizes.s.horizontalSpace,
              Image.asset(
                AppAssets.summery,
                width: imageSize,
                height: imageSize,
                fit: BoxFit.contain,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final ExpenseEntryModel expenseEntryModel;

  const _TransactionItem({required this.expenseEntryModel});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final category = ExpenseCategory.getById(expenseEntryModel.category);
    final timeStr = DateFormat(
      'jm',
      context.locale.languageCode,
    ).format(expenseEntryModel.date);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.m, vertical: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              category.icon,
              color: category.color,
              size: AppSizes.iconS,
            ),
          ),
          AppSizes.m.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expenseEntryModel.title,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (expenseEntryModel.description.isNotEmpty) ...[
                  4.verticalSpace,
                  Text(
                    expenseEntryModel.description,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          AppSizes.s.horizontalSpace,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${expenseEntryModel.amount.formatAmount} ${'currency_short'.tr()}',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: AppColors.expense,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
              ),
              4.verticalSpace,
              Text(
                timeStr,
                style: context.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
                maxLines: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
