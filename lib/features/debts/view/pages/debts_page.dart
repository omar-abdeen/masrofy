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
import 'package:masrofy/features/debts/controller/debts_controller.dart';
import 'package:masrofy/features/debts/models/debts_model.dart';
import 'package:masrofy/features/debts/view/pages/widgets/debt_card.dart';
import 'package:masrofy/features/debts/view/pages/widgets/debts_form.dart';
import 'package:masrofy/features/debts/view/pages/widgets/debts_summery_card.dart';

class DebtsPage extends ConsumerStatefulWidget {
  const DebtsPage({super.key});

  @override
  ConsumerState<DebtsPage> createState() => _DebtsPageState();
}

class _DebtsPageState extends ConsumerState<DebtsPage> {
  int _selectedTabIndex = 0;
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final debtsState = ref.watch(debtsControllerProvider);

    return AppScaffold(
      isDark: context.isDarkMode,
      child: RefreshIndicator(
        onRefresh: () =>
            ref.read(debtsControllerProvider.notifier).refreshDebts(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomAppBar(
                title: 'debts_title'.tr(),
                onAddPressed: _showAddDebtSheet,
              ),
              AppSizes.m.verticalSpace,
              debtsState.when(
                data: (List<DebtModel> debts) {
                  final isDark = context.isDarkMode;
                  final tabDebts = _selectedTabIndex == 1
                      ? debts.where((debt) => debt.isPaid).toList()
                      : debts.where((debt) => !debt.isPaid).toList();
                  final filteredDebts = _selectedDate != null
                      ? tabDebts
                            .where(
                              (d) => isSameCalendarDay(
                                d.effectiveDate,
                                _selectedDate!,
                              ),
                            )
                            .toList()
                      : tabDebts;
                  final groupedDebts = groupItemsByDate(
                    context,
                    filteredDebts,
                    (d) => d.effectiveDate,
                  );

                  final totalRemaining = debts
                      .where((debt) => !debt.isPaid)
                      .fold<double>(
                        0,
                        (sum, debt) => sum + debt.remainingAmount,
                      );

                  final totalAmount = debts.fold<double>(
                    0,
                    (sum, debt) => sum + debt.totalAmount,
                  );

                  final paidPercentage = totalAmount <= 0
                      ? 0.0
                      : ((totalAmount -
                                    debts.fold<double>(
                                      0,
                                      (sum, debt) => sum + debt.remainingAmount,
                                    )) /
                                totalAmount *
                                100)
                            .clamp(0.0, 100.0)
                            .toDouble();

                  return Column(
                    children: [
                      DebtsSummaryCard(
                        totalRemaining: totalRemaining,
                        paidPercentage: paidPercentage,
                      ),
                      AppSizes.l.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: _buildTabItem(
                              'debts_tab_active'.tr(),
                              index: 0,
                            ),
                          ),
                          AppSizes.l.horizontalSpace,
                          Flexible(
                            child: _buildTabItem(
                              'debts_tab_paid'.tr(),
                              index: 1,
                            ),
                          ),
                        ],
                      ),

                      AppSizes.m.verticalSpace,
                      DateFilterBar(
                        selectedDate: _selectedDate,
                        accentColor: AppColors.debt,
                        onDateChanged: (date) =>
                            setState(() => _selectedDate = date),
                      ),
                      AppSizes.m.verticalSpace,
                      if (filteredDebts.isEmpty)
                        Center(
                          child: Column(
                            children: [
                              AppSizes.xxl.verticalSpace,
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                size: AppSizes.iconXL,
                                color: AppColors.grey400,
                              ),
                              AppSizes.m.verticalSpace,
                              Text(
                                'debts_empty'.tr(),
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
                          itemCount: groupedDebts.keys.length,
                          itemBuilder: (context, index) {
                            final dateLabel = groupedDebts.keys.elementAt(
                              index,
                            );
                            final items = groupedDebts[dateLabel]!;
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
                                    final debt = items[itemIndex];
                                    return DebtCard(
                                      debt: debt,
                                      onTap: () =>
                                          _showDebtFormSheet(debt: debt),
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                    ],
                  );
                },
                loading: () => SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.55,
                  child: const Center(
                    child: CircularProgressIndicator.adaptive(),
                  ),
                ),
                error: (error, stackTrace) => SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.55,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'debts_load_error'.tr(),
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        AppSizes.m.verticalSpace,
                        FilledButton.icon(
                          onPressed: () => ref
                              .read(debtsControllerProvider.notifier)
                              .refreshDebts(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text('retry'.tr()),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ).paddingAll(AppSizes.screenPadding),
        ),
      ),
    );
  }

  Future<void> _showAddDebtSheet() async {
    await _showDebtFormSheet();
  }

  Future<void> _showDebtFormSheet({DebtModel? debt}) async {
    final isDark = context.isDarkMode;
    final isEditing = debt != null;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return DebtFormSheet(
          isDark: isDark,
          isEditing: isEditing,
          initialTitle: debt?.title ?? '',
          initialCreditor: debt?.creditor ?? '',
          initialTotal: debt?.totalAmount.toStringAsFixed(0) ?? '',
          initialPaid: debt?.paidAmount.toStringAsFixed(0) ?? '',
          onDelete: isEditing
              ? () async {
                  Navigator.of(sheetContext).pop();
                  await _deleteDebt(debt);
                }
              : null,
          onSave: (titleText, creditorText, totalText, paidText) async {
            if (!mounted) return;
            final title = titleText.trim();
            final creditor = creditorText.trim();
            final total = parseAmount(totalText);
            final paid = paidText.isEmpty ? 0.0 : parseAmount(paidText);

            if (title.isEmpty ||
                creditor.isEmpty ||
                total == null ||
                total <= 0 ||
                paid == null ||
                paid < 0 ||
                paid > total) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('debts_validation_error'.tr())),
              );
              return;
            }

            final updatedDebt = DebtModel(
              id: debt?.id ?? '',
              title: title,
              creditor: creditor,
              totalAmount: total,
              paidAmount: paid,
              date: debt?.date ?? DateTime.now(),
            );

            try {
              final notifier = ref.read(debtsControllerProvider.notifier);
              if (isEditing) {
                await notifier.updateDebt(updatedDebt);
              } else {
                await notifier.addDebt(updatedDebt);
              }

              if (!mounted) return;
              if (ref.read(debtsControllerProvider).hasError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEditing
                          ? 'debts_update_error'.tr()
                          : 'debts_add_error'.tr(),
                    ),
                  ),
                );
                return;
              }
              if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isEditing
                        ? 'debts_update_success'.tr()
                        : 'debts_add_success'.tr(),
                  ),
                ),
              );
            } catch (error, stackTrace) {
              debugPrint('Failed to save debt: $error');
              debugPrintStack(stackTrace: stackTrace);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isEditing
                        ? 'debts_update_error'.tr()
                        : 'debts_add_error'.tr(),
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }

  Future<void> _deleteDebt(DebtModel debt) async {
    if (!mounted) return;
    try {
      await ref.read(debtsControllerProvider.notifier).deleteDebt(debt.id);
      if (!mounted) return;
      if (ref.read(debtsControllerProvider).hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('debts_delete_error'.tr())));
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('debts_delete_success'.tr())));
    } catch (error, stackTrace) {
      debugPrint('Failed to delete debt: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('debts_delete_error'.tr())));
    }
  }

  Widget _buildTabItem(String label, {required int index}) {
    final isSelected = _selectedTabIndex == index;
    final isDark = context.isDarkMode;
    final activeColor = AppColors.debt;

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
}
