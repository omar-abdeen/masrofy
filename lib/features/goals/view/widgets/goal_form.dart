import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';

class GoalForm extends StatefulWidget {
  final bool isEditing;
  final String initialTitle;
  final String initialCurrent;
  final String initialTarget;
  final VoidCallback? onDelete;
  final void Function(String title, String current, String target) onSave;

  const GoalForm({
    super.key,
    required this.isEditing,
    required this.initialTitle,
    required this.initialCurrent,
    required this.initialTarget,
    required this.onDelete,
    required this.onSave,
  });

  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _currentController;
  late final TextEditingController _targetController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _currentController = TextEditingController(text: widget.initialCurrent);
    _targetController = TextEditingController(text: widget.initialTarget);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _currentController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.borderDark : AppColors.grey300,
                borderRadius: BorderRadius.circular(999),
              ),
            ).center(),
            AppSizes.m.verticalSpace,
            Text(
              widget.isEditing ? 'goals_form_edit'.tr() : 'goals_form_add'.tr(),
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSizes.m.verticalSpace,
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'goals_form_name'.tr(),
                border: const OutlineInputBorder(),
              ),
            ),
            AppSizes.m.verticalSpace,
            TextField(
              controller: _currentController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'goals_form_current'.tr(),
                border: const OutlineInputBorder(),
              ),
            ),
            AppSizes.m.verticalSpace,
            TextField(
              controller: _targetController,
              textInputAction: TextInputAction.done,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'goals_form_target'.tr(),
                border: const OutlineInputBorder(),
              ),
            ),
            AppSizes.l.verticalSpace,
            Column(
              children: [
                if (widget.isEditing && widget.onDelete != null)
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: widget.onDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: Text('goals_form_delete'.tr()),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => widget.onSave(
                      _titleController.text,
                      _currentController.text,
                      _targetController.text,
                    ),
                    child: Text(
                      widget.isEditing
                          ? 'goals_form_update'.tr()
                          : 'goals_form_save'.tr(),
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
