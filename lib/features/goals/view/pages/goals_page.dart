import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/num_extension.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/core/utils/amount_parser.dart';
import 'package:masrofy/core/widgets/custom_app_bar.dart';
import 'package:masrofy/core/widgets/custom_app_scaffold.dart';
import 'package:masrofy/core/widgets/date_group_helper.dart';
import 'package:masrofy/features/goals/controllers/goal_controller.dart';
import 'package:masrofy/features/goals/models/goal_model.dart';
import 'package:masrofy/features/goals/view/widgets/goal_card.dart';
import 'package:masrofy/features/goals/view/widgets/goal_form.dart';
import 'package:masrofy/features/goals/view/widgets/summery_card.dart';

class GoalsPage extends ConsumerStatefulWidget {
  const GoalsPage({super.key});

  @override
  ConsumerState<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends ConsumerState<GoalsPage> {
  int _selectedTabIndex = 0;
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final goalsController = ref.watch(goalsControllerProvider);

    return AppScaffold(
      isDark: context.isDarkMode,
      child: RefreshIndicator(
        onRefresh: () => ref.read(goalsControllerProvider.notifier).refresh(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomAppBar(
                title: 'goals_title'.tr(),
                onAddPressed: _showAddGoalSheet,
              ),
              AppSizes.m.verticalSpace,
              goalsController.when(
                data: (List<GoalModel> goals) {
                  final isDark = context.isDarkMode;
                  final tabGoals = _selectedTabIndex == 1
                      ? goals.where((goal) => !goal.isActive).toList()
                      : goals.where((goal) => goal.isActive).toList();
                  final filteredGoals = _selectedDate != null
                      ? tabGoals
                            .where(
                              (g) => isSameCalendarDay(
                                g.effectiveDate,
                                _selectedDate!,
                              ),
                            )
                            .toList()
                      : tabGoals;
                  final groupedGoals = groupItemsByDate(
                    context,
                    filteredGoals,
                    (g) => g.effectiveDate,
                  );
                  return Column(
                    children: [
                      GoalsSummaryCard(
                        total: goals.length.toString(),
                        achieved: goals
                            .where((goal) => !goal.isActive)
                            .length
                            .toString(),
                      ),
                      AppSizes.l.verticalSpace,

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: _buildTabItem(
                              'goals_tab_active'.tr(),
                              index: 0,
                            ),
                          ),
                          AppSizes.l.horizontalSpace,
                          Flexible(
                            child: _buildTabItem(
                              'goals_tab_completed'.tr(),
                              index: 1,
                            ),
                          ),
                        ],
                      ),
                      AppSizes.m.verticalSpace,
                      DateFilterBar(
                        selectedDate: _selectedDate,
                        accentColor: AppColors.purple,
                        onDateChanged: (date) =>
                            setState(() => _selectedDate = date),
                      ),
                      AppSizes.m.verticalSpace,

                      if (filteredGoals.isEmpty)
                        Center(
                          child: Column(
                            children: [
                              AppSizes.xxl.verticalSpace,
                              Icon(
                                Icons.track_changes_outlined,
                                size: AppSizes.iconXL,
                                color: AppColors.grey400,
                              ),
                              AppSizes.m.verticalSpace,
                              Text(
                                'goals_empty'.tr(),
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.grey500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: groupedGoals.keys.length,
                          itemBuilder: (context, index) {
                            final dateLabel = groupedGoals.keys.elementAt(
                              index,
                            );
                            final items = groupedGoals[dateLabel]!;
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
                                  separatorBuilder: (context, index) =>
                                      AppSizes.m.verticalSpace,
                                  itemBuilder: (context, itemIndex) {
                                    final goal = items[itemIndex];
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.rL,
                                      ),
                                      onTap: () =>
                                          _showAddGoalSheet(goal: goal),
                                      child: GoalCard(
                                        goal: goal,
                                        icon: Icons.savings_rounded,
                                        color: AppColors.purple,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      AppSizes.m.verticalSpace,
                    ],
                  );
                },
                error: (error, stackTrace) => SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.55,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'goals_load_error'.tr(),
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        AppSizes.m.verticalSpace,
                        FilledButton.icon(
                          onPressed: () => ref
                              .read(goalsControllerProvider.notifier)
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
      ),
    );
  }

  Widget _buildTabItem(String label, {required int index}) {
    final isSelected = _selectedTabIndex == index;
    final isDark = context.isDarkMode;
    final activeColor = AppColors.purple;

    return GestureDetector(
      onTap: () => setState(() => _selectedTabIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.textTheme.titleSmall?.copyWith(
              color: isSelected
                  ? activeColor
                  : (isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          AppSizes.xs.verticalSpace,
          Container(
            width: 70.w,
            height: 2.h,
            decoration: BoxDecoration(
              color: isSelected ? activeColor : Colors.transparent,
              borderRadius: 1.r.radius,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteGoal(GoalModel goal) async {
    if (!mounted) return;
    try {
      await ref.read(goalsControllerProvider.notifier).deleteGoal(goal.id);
      if (!mounted) return;
      if (ref.read(goalsControllerProvider).hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('goals_delete_error'.tr())));
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('goals_delete_success'.tr())));
    } catch (error, stackTrace) {
      debugPrint('Failed to delete goal: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('goals_delete_error'.tr())));
    }
  }

  Future<void> _onSave(
    BuildContext sheetContext, {
    GoalModel? goal,
    required String titleInput,
    required String currentInput,
    required String targetInput,
  }) async {
    if (!mounted) return;
    final isEditing = goal != null;
    final currentText = currentInput.trim();
    final current = currentText.isEmpty ? 0.0 : parseAmount(currentText);
    final target = parseAmount(targetInput);
    final title = titleInput.trim();
    if (title.isEmpty ||
        current == null ||
        current < 0 ||
        target == null ||
        target <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('goals_validation_error'.tr())));
      return;
    }
    final newGoal = GoalModel(
      id: goal?.id ?? '',
      title: title,
      current: current,
      target: target,
      date: goal?.date ?? DateTime.now(),
    );
    try {
      final controller = ref.read(goalsControllerProvider.notifier);
      if (!isEditing) {
        await controller.addGoal(newGoal);
      } else {
        await controller.updateGoal(newGoal);
      }
      if (!mounted) return;
      if (ref.read(goalsControllerProvider).hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing ? 'goals_update_error'.tr() : 'goals_add_error'.tr(),
            ),
          ),
        );
        return;
      }
      if (sheetContext.mounted) Navigator.of(sheetContext).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'goals_update_success'.tr() : 'goals_add_success'.tr(),
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to save goal: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'goals_update_error'.tr() : 'goals_add_error'.tr(),
          ),
        ),
      );
    }
  }

  Future<void> _showAddGoalSheet({GoalModel? goal}) async {
    final isEditing = goal != null;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return GoalForm(
          isEditing: isEditing,
          initialTitle: goal?.title ?? '',
          initialCurrent: goal?.current.toStringAsFixed(0) ?? '',
          initialTarget: goal?.target.toStringAsFixed(0) ?? '',
          onDelete: isEditing
              ? () async {
                  Navigator.of(sheetContext).pop();
                  await _deleteGoal(goal);
                }
              : null,
          onSave: (title, current, target) => _onSave(
            sheetContext,
            goal: isEditing ? goal : null,
            titleInput: title,
            currentInput: current,
            targetInput: target,
          ),
        );
      },
    );
  }
}
