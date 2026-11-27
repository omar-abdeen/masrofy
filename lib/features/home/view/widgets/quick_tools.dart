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
import 'package:masrofy/features/home/view/pages/home_page.dart';

class QuickTools extends ConsumerWidget {
  const QuickTools({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tools = [
      {
        'label': 'goals'.tr(),
        'icon': Icons.track_changes_rounded,
        'color': AppColors.purple,
        'route': AppRoutes.goals,
      },
      {
        'label': 'debts'.tr(),
        'icon': Icons.account_balance_wallet_rounded,
        'color': AppColors.warning,
        'route': AppRoutes.debts,
      },
      {
        'label': 'income'.tr(),
        'icon': Icons.trending_up_rounded,
        'color': AppColors.income,
        'route': AppRoutes.income,
      },
      {
        'label': 'expenses'.tr(),
        'icon': Icons.shopping_bag_rounded,
        'color': AppColors.expense,
        'route': '',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'home_quick_tools'.tr(),
            style: context.textTheme.titleMedium,
          ),
        ),
        AppSizes.m.verticalSpace,

        Row(
          children: List.generate(tools.length, (i) {
            final tool = tools[i];
            final color = tool['color'] as Color;
            final route = tool['route'] as String;

            return Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  end: i < tools.length - 1 ? 8.w : 0,
                ),
                child: Container(
                  constraints: BoxConstraints(minHeight: 80.h),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? AppColors.cardDark
                        : Colors.white,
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
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () {
                      if (route.isNotEmpty) {
                        context.push(route);
                      } else {
                        ref.read(homeTabIndexProvider.notifier).setTab(3);
                      }
                    },
                    borderRadius: AppSizes.rL.radius,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 10.h,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 42.r,
                            height: 42.r,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              tool['icon'] as IconData,
                              color: color,
                              size: AppSizes.iconM,
                            ),
                          ),
                          AppSizes.xs.verticalSpace,
                          Text(
                            tool['label'] as String,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.isDarkMode
                                  ? AppColors.textPrimaryDark
                                  : AppColors.grey700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    ).paddingHorizontal(AppSizes.m);
  }
}
