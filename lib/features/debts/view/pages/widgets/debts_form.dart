import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';

class DebtFormSheet extends StatefulWidget {
  const DebtFormSheet({
    super.key,
    required this.isDark,
    required this.isEditing,
    required this.initialTitle,
    required this.initialCreditor,
    required this.initialTotal,
    required this.initialPaid,
    required this.onSave,
    required this.onDelete,
  });

  final bool isDark;
  final bool isEditing;
  final String initialTitle;
  final String initialCreditor;
  final String initialTotal;
  final String initialPaid;
  final void Function(String title, String creditor, String total, String paid)
  onSave;
  final VoidCallback? onDelete;

  @override
  State<DebtFormSheet> createState() => _DebtFormSheetState();
}

class _DebtFormSheetState extends State<DebtFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _creditorController;
  late final TextEditingController _totalController;
  late final TextEditingController _paidController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _creditorController = TextEditingController(text: widget.initialCreditor);
    _totalController = TextEditingController(text: widget.initialTotal);
    _paidController = TextEditingController(text: widget.initialPaid);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _creditorController.dispose();
    _totalController.dispose();
    _paidController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.surfaceDark : Colors.white,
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
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? AppColors.borderDark
                      : AppColors.grey300,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            AppSizes.m.verticalSpace,
            Text(
              widget.isEditing ? 'debts_form_edit'.tr() : 'debts_form_add'.tr(),
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSizes.m.verticalSpace,
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'debts_form_title'.tr(),
                border: const OutlineInputBorder(),
              ),
            ),
            AppSizes.m.verticalSpace,
            TextField(
              controller: _creditorController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'debts_form_creditor'.tr(),
                border: const OutlineInputBorder(),
              ),
            ),
            AppSizes.m.verticalSpace,
            TextField(
              controller: _totalController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'debts_form_total'.tr(),
                border: const OutlineInputBorder(),
              ),
            ),
            AppSizes.m.verticalSpace,
            TextField(
              controller: _paidController,
              textInputAction: TextInputAction.done,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'debts_form_paid'.tr(),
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
                      child: Text('debts_form_delete'.tr()),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => widget.onSave(
                      _titleController.text,
                      _creditorController.text,
                      _totalController.text,
                      _paidController.text,
                    ),
                    child: Text(
                      widget.isEditing
                          ? 'debts_form_update'.tr()
                          : 'debts_form_save'.tr(),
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
