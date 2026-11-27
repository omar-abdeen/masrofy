import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/features/income/data/category.dart';

class IncomeFormSheet extends StatelessWidget {
  const IncomeFormSheet({
    super.key,
    required this.isDark,
    required this.isEditing,
    required this.titleController,
    required this.descriptionController,
    required this.amountController,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onSave,
    required this.onDelete,
  });

  final bool isDark;
  final bool isEditing;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController amountController;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onSave;
  final VoidCallback? onDelete;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.borderDark : AppColors.grey300,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            AppSizes.m.verticalSpace,

            // Title
            Text(
              isEditing ? 'income_form_edit'.tr() : 'income_form_add'.tr(),
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            AppSizes.l.verticalSpace,

            // Title field
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'income_form_name'.tr(),
                hintText: 'income_form_hint'.tr(),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.title_rounded),
              ),
            ),
            AppSizes.m.verticalSpace,

            // Amount field
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                labelText: 'amount'.tr(),
                hintText: '0.00',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.payments_rounded),
                suffixText: 'currency_short'.tr(),
              ),
            ),
            AppSizes.m.verticalSpace,

            // Description field
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: 'description_optional'.tr(),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.notes_rounded),
              ),
            ),
            AppSizes.l.verticalSpace,

            // Category selector
            Text(
              'category'.tr(),
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.start,
            ),
            AppSizes.s.verticalSpace,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(IncomeCategories.values.length, (
                  index,
                ) {
                  final category = IncomeCategories.values[index];
                  final key = category.key;
                  final isSelected = selectedCategory == key;
                  final color = category.color;

                  return Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: index < IncomeCategories.values.length - 1
                          ? 12.w
                          : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => onCategoryChanged(key),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 50.r,
                            height: 50.r,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color
                                  : color.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(color: Colors.white, width: 2)
                                  : null,
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: color.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              category.icon,
                              color: isSelected ? Colors.white : color,
                              size: 22.sp,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            category.localizedLabel,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: isSelected
                                  ? (isDark ? Colors.white : Colors.black)
                                  : AppColors.grey500,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 10.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            AppSizes.l.verticalSpace,

            // Actions
            Column(
              children: [
                if (isEditing && onDelete != null)
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: onDelete,
                      child: Text(
                        'income_form_delete'.tr(),
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onSave,
                    child: Text(
                      isEditing
                          ? 'income_form_update'.tr()
                          : 'income_form_save'.tr(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
