import 'dart:math';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/num_extension.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/features/expenses/controller/expense_controller.dart';
import 'package:masrofy/features/expenses/models/expense_category.dart';
import 'package:masrofy/features/home/controllers/reports_provider.dart';
import 'package:masrofy/features/home/models/category_report_model.dart';
import 'package:masrofy/features/income/controller/income_controller.dart';

class ReportsTab extends ConsumerWidget {
  const ReportsTab({super.key});

  String _filterLabel(ReportsFilter filter) {
    return switch (filter) {
      ReportsFilter.thisMonth => 'filter_this_month'.tr(),
      ReportsFilter.lastMonth => 'filter_last_month'.tr(),
      ReportsFilter.thisYear => 'filter_this_year'.tr(),
      ReportsFilter.all => 'filter_all'.tr(),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(reportsDataProvider);
    final filter = ref.watch(reportsFilterProvider);
    final isDark = context.isDarkMode;

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          ref.read(incomeControllerProvider.notifier).refresh(),
          ref.read(expenseControllerProvider.notifier).refresh(),
        ]);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ──
            Center(
              child: Text(
                'reports_title'.tr(),
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            AppSizes.m.verticalSpace,

            // ── Period Filter Pill ──
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PopupMenuButton<ReportsFilter>(
                initialValue: filter,
                onSelected: (filter) {
                  ref.read(reportsFilterProvider.notifier).setFilter(filter);
                },
                itemBuilder: (context) => ReportsFilter.values.map((filter) {
                  return PopupMenuItem<ReportsFilter>(
                    value: filter,
                    child: Text(
                      _filterLabel(filter),
                      style: context.textTheme.bodyMedium,
                    ),
                  );
                }).toList(),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.rM),
                    border: Border.all(
                      color: isDark
                          ? AppColors.borderDark
                          : AppColors.borderLight,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _filterLabel(filter),
                        style: context.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      AppSizes.xs.horizontalSpace,
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: AppSizes.iconS,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AppSizes.m.verticalSpace,
            controller.when(
              error: (error, stackTrace) => SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('reports_error'.tr(), textAlign: TextAlign.center),
                      AppSizes.m.verticalSpace,
                      FilledButton.icon(
                        onPressed: () {
                          ref.read(incomeControllerProvider.notifier).refresh();
                          ref
                              .read(expenseControllerProvider.notifier)
                              .refresh();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text('retry'.tr()),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: const Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
              ),

              data: (data) {
                String? getChangeText(double? change) {
                  if (change == null || change == 0.0) return null;
                  final sign = change > 0 ? '▲' : '▼';
                  return '$sign ${change.abs().toStringAsFixed(1)}%';
                }

                Color getChangeColor(double? change, bool isIncome) {
                  if (change == null) return Colors.transparent;
                  if (isIncome) {
                    return change >= 0 ? AppColors.income : AppColors.expense;
                  } else {
                    return change >= 0 ? AppColors.expense : AppColors.income;
                  }
                }

                final subText = filter == ReportsFilter.thisYear
                    ? 'reports_from_last_year'.tr()
                    : 'reports_from_last_month'.tr();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _StatCard(
                          label: 'reports_total_income'.tr(),
                          amount: data.totalIncome.formatAmount,
                          changeText: getChangeText(data.incomeChange),
                          changeColor: getChangeColor(data.incomeChange, true),
                          subText: data.incomeChange != null ? subText : '',
                        ),
                        AppSizes.m.horizontalSpace,
                        _StatCard(
                          label: 'reports_total_expenses'.tr(),
                          amount: data.totalExpense.formatAmount,
                          changeText: getChangeText(data.expenseChange),
                          changeColor: getChangeColor(
                            data.expenseChange,
                            false,
                          ),
                          subText: data.expenseChange != null ? subText : '',
                        ),
                      ],
                    ),
                    AppSizes.m.verticalSpace,
                    Row(
                      children: [
                        _StatCard(
                          label: 'reports_net_income'.tr(),
                          amount: data.netIncome.formatAmount,
                          subText: '',
                        ),
                        AppSizes.m.horizontalSpace,
                        _StatCard(
                          label: 'reports_savings_rate'.tr(),
                          amount: '${data.savingsRate.toStringAsFixed(0)}%',
                          subText: 'reports_of_income'.tr(),
                          isPercentage: true,
                        ),
                      ],
                    ),
                    AppSizes.l.verticalSpace,
                    Container(
                      padding: AppSizes.m.allPadding,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : Colors.white,
                        borderRadius: AppSizes.rXL.radius,
                        border: Border.all(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Column(
                        children: [
                          // Section Title
                          Text(
                            'reports_expenses_by_category'.tr(),
                            style: context.textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          AppSizes.l.verticalSpace,

                          // Donut Chart
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: 200.r,
                              maxHeight: 200.r,
                            ),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: _DonutChart(
                                data.categoryItems,
                                totalExpense: data.totalExpense,
                              ),
                            ),
                          ),
                          AppSizes.l.verticalSpace,

                          // Category Legend
                          _CategoryLegend(data.categoryItems),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ).paddingAll(AppSizes.screenPadding),
      ),
    );
  }
}

// ── Stat Card ──
class _StatCard extends StatelessWidget {
  final String label;
  final String amount;
  final String? changeText;
  final Color? changeColor;
  final String subText;
  final bool isPercentage;

  const _StatCard({
    required this.label,
    required this.amount,
    this.changeText,
    this.changeColor,
    required this.subText,
    this.isPercentage = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      padding: 14.allPadding,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.rL),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.textTheme.bodySmall?.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSizes.s.verticalSpace,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(amount, style: context.textTheme.titleLarge),
                if (!isPercentage) ...[
                  4.horizontalSpace,
                  Text(
                    'currency_short'.tr(),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (changeText != null) ...[
            AppSizes.s.verticalSpace,
            Text(
              changeText!,
              style: context.textTheme.labelSmall?.copyWith(color: changeColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (subText.isNotEmpty) ...[
            4.verticalSpace,
            Text(
              subText,
              style: context.textTheme.labelSmall?.copyWith(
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
    ).expanded();
  }
}

// ── Donut Chart (Custom Painter) ──
class _DonutChart extends StatelessWidget {
  final List<CategoryReportModel> categoryItems;
  final double totalExpense;
  const _DonutChart(this.categoryItems, {required this.totalExpense});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DonutChartPainter(
        isDark: context.isDarkMode,
        categoryItems: categoryItems,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'reports_total'.tr(),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.isDarkMode
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
                4.verticalSpace,
                Text(
                  totalExpense.formatAmount,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final bool isDark;
  final List<CategoryReportModel> categoryItems;

  _DonutChartPainter({required this.isDark, required this.categoryItems});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 26.0;
    final radius = max(0.0, min(size.width, size.height) / 2 - strokeWidth / 2);
    const gapAngle = 0.04; // small gap between segments

    // Background ring
    final bgPaint = Paint()
      ..color = isDark ? AppColors.borderDark : AppColors.grey100
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    if (categoryItems.isEmpty) {
      return;
    }

    // Draw segments
    var startAngle = -pi / 2; // start from top
    for (final item in categoryItems) {
      if (item.percentage <= 0) continue;
      final sweepAngle = 2 * pi * item.percentage - gapAngle;
      if (sweepAngle <= 0) continue;

      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      isDark != oldDelegate.isDark ||
      categoryItems != oldDelegate.categoryItems;
}

// ── Category Legend ──
class _CategoryLegend extends StatelessWidget {
  final List<CategoryReportModel> categoryItems;
  const _CategoryLegend(this.categoryItems);

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    if (categoryItems.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Text(
          'reports_no_expenses'.tr(),
          style: context.textTheme.bodyMedium?.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      children: categoryItems.map((cat) {
        return Padding(
          padding: 6.h.verticalPadding,
          child: Row(
            children: [
              // Color dot
              Container(
                width: 10.r,
                height: 10.r,
                decoration: BoxDecoration(
                  color: cat.color,
                  shape: BoxShape.circle,
                ),
              ),
              AppSizes.s.horizontalSpace,
              // Category name
              Expanded(
                child: Text(
                  ExpenseCategory.getById(cat.categoryId).localizedName,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppSizes.s.horizontalSpace,
              // Percentage
              Text(
                "${(cat.percentage * 100).toStringAsFixed(0)} %",
                style: context.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSizes.m.horizontalSpace,
              // Amount
              Text(
                "${cat.amount.formatAmount} ${'currency_short'.tr()}",
                style: context.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
