import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/num_extension.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/routes/app_routes.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/features/home/controllers/statistics_providers.dart';
import 'package:masrofy/features/home/view/pages/home_page.dart';

class OverviewSection extends ConsumerWidget {
  const OverviewSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayExpense = ref.watch(todayExpenseProvider);
    final income = ref.watch(thisMonthIncomeProvider);
    final debts = ref.watch(unpaidDebtsProvider);
    final goals = ref.watch(goalsProgressProvider);

    final overviewItems = [
      {
        'title': 'home_today_expenses'.tr(),
        'value': todayExpense.when(
          data: (value) => value.formatAmount,
          loading: () => '',
          error: (error, stackTrace) => '',
        ),
        'currency': 'currency_short'.tr(),
        'icon': Icons.account_balance_wallet_outlined,
        'isLoading': todayExpense.isLoading,
        'hasError': todayExpense.hasError,
        'color': AppColors.error,
        'valueColor': context.isDarkMode
            ? AppColors.textPrimaryDark
            : AppColors.grey800,
        'onTap': () => ref.read(homeTabIndexProvider.notifier).setTab(3),
      },
      {
        'title': 'home_month_income'.tr(),
        'value': income.when(
          data: (value) => value.formatAmount,
          loading: () => '',
          error: (error, stackTrace) => '',
        ),
        'currency': 'currency_short'.tr(),
        'icon': Icons.account_balance_wallet_outlined,
        'isLoading': income.isLoading,
        'hasError': income.hasError,
        'color': AppColors.success,
        'valueColor': AppColors.success,
        'onTap': () => context.push(AppRoutes.income),
      },
      {
        'title': 'home_total_debts'.tr(),
        'value': debts.when(
          data: (value) => value.formatAmount,
          loading: () => '',
          error: (error, stackTrace) => '',
        ),
        'currency': 'currency_short'.tr(),
        'icon': Icons.account_balance_wallet_outlined,
        'isLoading': debts.isLoading,
        'hasError': debts.hasError,
        'color': AppColors.warning,
        'valueColor': AppColors.error,
        'onTap': () => context.push(AppRoutes.debts),
      },
      {
        'title': 'home_completed_goals'.tr(),
        'value': goals.when(
          data: (value) => '${value.completed} / ${value.total}',
          loading: () => '',
          error: (error, stackTrace) => '',
        ),
        'currency': '',
        'icon': Icons.track_changes_rounded,
        'isLoading': goals.isLoading,
        'hasError': goals.hasError,
        'color': AppColors.saving,
        'valueColor': AppColors.saving,
        'onTap': () => context.push(AppRoutes.goals),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'home_overview'.tr(),
            style: context.textTheme.titleMedium,
          ),
        ),
        AppSizes.m.verticalSpace,
        Container(
          decoration: BoxDecoration(
            color: context.isDarkMode ? AppColors.cardDark : Colors.white,
            borderRadius: AppSizes.rL.radius,
            border: Border.all(
              color: context.isDarkMode
                  ? AppColors.borderDark
                  : AppColors.grey200,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: overviewItems.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 0.5,
              color: context.isDarkMode
                  ? AppColors.dividerDark
                  : AppColors.grey200,
            ),
            itemBuilder: (context, index) {
              final item = overviewItems[index];
              final itemLoading = item['isLoading'] as bool;
              final itemHasError = item['hasError'] as bool;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: item['onTap'] as VoidCallback?,
                  borderRadius: index == 0
                      ? BorderRadius.vertical(top: Radius.circular(AppSizes.rL))
                      : index == overviewItems.length - 1
                      ? BorderRadius.vertical(
                          bottom: Radius.circular(AppSizes.rL),
                        )
                      : BorderRadius.zero,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.m,
                      vertical: 14.h,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36.r,
                          height: 36.r,
                          decoration: BoxDecoration(
                            color: (item['color'] as Color).withValues(
                              alpha: 0.12,
                            ),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            item['icon'] as IconData,
                            size: AppSizes.iconM,
                            color: item['color'] as Color,
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: Text(
                            item['title'] as String,
                            style: context.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.isDarkMode
                                  ? AppColors.textPrimaryDark
                                  : AppColors.grey700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        AppSizes.s.horizontalSpace,
                        if (itemLoading)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator.adaptive(
                              strokeWidth: 2,
                            ),
                          )
                        else if (itemHasError)
                          Tooltip(
                            message: 'home_summary_unavailable'.tr(),
                            child: Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: AppSizes.iconS,
                            ),
                          )
                        else
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item['value'] as String,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: item['valueColor'] as Color,
                                ),
                              ),
                              if ((item['currency'] as String).isNotEmpty) ...[
                                4.horizontalSpace,
                                Text(
                                  item['currency'] as String,
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: item['valueColor'] as Color,
                                  ),
                                ),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ).paddingHorizontal(AppSizes.m);
  }
}
