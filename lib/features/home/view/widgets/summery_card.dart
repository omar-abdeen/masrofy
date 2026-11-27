import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/constants/app_assets.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/num_extension.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/features/home/controllers/statistics_providers.dart';

class SummeryCard extends ConsumerStatefulWidget {
  const SummeryCard({super.key});

  @override
  ConsumerState<SummeryCard> createState() => _SummeryCardState();
}

class _SummeryCardState extends ConsumerState<SummeryCard> {
  bool _obscureBalances = false;

  @override
  Widget build(BuildContext context) {
    final incomeState = ref.watch(thisMonthIncomeProvider);
    final expenseState = ref.watch(thisMonthExpenseProvider);
    final balanceState = ref.watch(thisMonthBalanceProvider);
    final income = incomeState.when(
      data: (value) => value.formatAmount,
      loading: () => '—',
      error: (error, stackTrace) => '—',
    );
    final expense = expenseState.when(
      data: (value) => value.formatAmount,
      loading: () => '—',
      error: (error, stackTrace) => '—',
    );
    final balance = balanceState.when(
      data: (value) => value.formatAmount,
      loading: () => '—',
      error: (error, stackTrace) => '—',
    );
    final hasError =
        incomeState.hasError || expenseState.hasError || balanceState.hasError;
    final isLoading = ref.watch(isHomeSummaryLoadingProvider);
    const hiddenValue = '•••••';
    return Container(
      width: double.infinity,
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
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InkWell(
              onTap: () => setState(() => _obscureBalances = !_obscureBalances),
              borderRadius: AppSizes.rS.radius,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'home_financial_summary'.tr(),
                        style: context.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppSizes.s.horizontalSpace,
                    Icon(
                      _obscureBalances
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.white,
                      size: AppSizes.iconS,
                    ),
                    if (isLoading) ...[
                      AppSizes.s.horizontalSpace,
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ],
                    if (hasError) ...[
                      AppSizes.s.horizontalSpace,
                      Tooltip(
                        message: 'home_summary_unavailable'.tr(),
                        child: const Icon(
                          Icons.error_outline_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          AppSizes.s.verticalSpace,

          LayoutBuilder(
            builder: (context, constraints) {
              final imageSize = (constraints.maxWidth * 0.27).clamp(
                72.0,
                112.0,
              );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'home_total_balance'.tr(),
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.7),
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
                                _obscureBalances ? hiddenValue : balance,
                                style: context.textTheme.displayMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                              if (balanceState.hasValue) ...[
                                AppSizes.s.horizontalSpace,
                                Text(
                                  'currency_egp'.tr(),
                                  style: context.textTheme.titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        AppSizes.xs.verticalSpace,
                        // Thin horizontal divider
                        Container(
                          height: 0.5,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                        AppSizes.s.verticalSpace,
                        Row(
                          children: [
                            Expanded(
                              child: CardSubTitle(
                                title: 'home_total_income'.tr(),
                                value: _obscureBalances ? hiddenValue : income,
                                hasValue: incomeState.hasValue,
                                color: AppColors.primaryLight,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSizes.s,
                              ),
                              child: Container(
                                width: 0.5,
                                height: 35.h,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            Expanded(
                              child: CardSubTitle(
                                title: 'home_total_expense'.tr(),
                                value: _obscureBalances ? hiddenValue : expense,
                                hasValue: expenseState.hasValue,
                                color: AppColors.debt,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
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
        ],
      ).paddingAll(AppSizes.s),
    );
  }
}

class CardSubTitle extends StatelessWidget {
  const CardSubTitle({
    super.key,
    required this.title,
    required this.color,
    required this.value,
    required this.hasValue,
  });
  final String title;
  final Color color;
  final String value;
  final bool hasValue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,

      children: [
        Text(
          title,
          style: context.textTheme.bodySmall?.copyWith(
            color: AppColors.white.withValues(alpha: 0.7),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        AppSizes.s.verticalSpace,
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: context.textTheme.titleMedium?.copyWith(color: color),
              ),
              if (hasValue) ...[
                AppSizes.s.horizontalSpace,
                Text(
                  'currency_egp'.tr(),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.primaryLight,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
