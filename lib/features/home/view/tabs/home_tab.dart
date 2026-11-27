import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/core/widgets/custom_app_scaffold.dart';
import 'package:masrofy/features/debts/controller/debts_controller.dart';
import 'package:masrofy/features/expenses/controller/expense_controller.dart';
import 'package:masrofy/features/goals/controllers/goal_controller.dart';
import 'package:masrofy/features/home/view/widgets/home_app_bar.dart';
import 'package:masrofy/features/home/view/widgets/overview_section.dart';
import 'package:masrofy/features/home/view/widgets/quick_tools.dart';
import 'package:masrofy/features/home/view/widgets/summery_card.dart';
import 'package:masrofy/features/income/controller/income_controller.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      isDark: context.isDarkMode,
      child: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(expenseControllerProvider.notifier).refresh(),
            ref.read(incomeControllerProvider.notifier).refresh(),
            ref.read(goalsControllerProvider.notifier).refresh(),
            ref.read(debtsControllerProvider.notifier).refreshDebts(),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              HomeAppBar().paddingAll(AppSizes.s),
              AppSizes.l.verticalSpace,
              SummeryCard().paddingAll(AppSizes.m),
              AppSizes.l.verticalSpace,
              QuickTools(),
              AppSizes.l.verticalSpace,
              OverviewSection(),
              AppSizes.l.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
