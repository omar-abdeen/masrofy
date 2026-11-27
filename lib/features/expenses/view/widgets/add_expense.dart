import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/utils/amount_parser.dart';
import 'package:masrofy/features/expenses/controller/expense_controller.dart';
import 'package:masrofy/features/expenses/models/expense_entry_model.dart';
import 'package:masrofy/features/expenses/view/widgets/expense_form.dart';

class AddExpenseBottomSheet {
  const AddExpenseBottomSheet._();

  static void show(BuildContext context, {ExpenseEntryModel? entry}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddExpenseSheet(entry: entry),
    );
  }
}

class _AddExpenseSheet extends ConsumerStatefulWidget {
  const _AddExpenseSheet({this.entry});

  final ExpenseEntryModel? entry;

  @override
  ConsumerState<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends ConsumerState<_AddExpenseSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  late String _category;
  late int _month;
  late int _year;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _titleController = TextEditingController(text: entry?.title ?? '');
    _descriptionController = TextEditingController(
      text: entry?.description ?? '',
    );
    _amountController = TextEditingController(
      text: entry != null ? entry.amount.toStringAsFixed(0) : '',
    );
    _category = entry?.category ?? 'food';
    _month = entry?.month ?? DateTime.now().month;
    _year = entry?.year ?? DateTime.now().year;
    _date = entry?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final sheetContext = context;
    final messenger = ScaffoldMessenger.of(sheetContext);
    return ExpenseFormSheet(
      isDark: context.isDarkMode,
      isEditing: entry != null,
      titleController: _titleController,
      descriptionController: _descriptionController,
      amountController: _amountController,
      selectedCategory: _category,
      onCategoryChanged: (value) => setState(() => _category = value),
      onDelete: entry == null
          ? null
          : () async {
              try {
                await ref
                    .read(expenseControllerProvider.notifier)
                    .deleteEntry(entry.id);
                if (!mounted || !sheetContext.mounted) return;
                Navigator.of(sheetContext).pop();
                messenger.showSnackBar(
                  SnackBar(content: Text('expenses_delete_success'.tr())),
                );
              } catch (_) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('save_error'.tr())),
                );
              }
            },
      onSave: () async {
        final title = _titleController.text.trim();
        final amount = parseAmount(_amountController.text);
        if (title.isEmpty || amount == null || amount <= 0) {
          messenger.showSnackBar(
            SnackBar(content: Text('expenses_validation_error'.tr())),
          );
          return;
        }
        final newEntry = ExpenseEntryModel(
          id: entry?.id ?? '',
          title: title,
          description: _descriptionController.text.trim(),
          amount: amount,
          date: _date,
          month: _month,
          year: _year,
          category: _category,
        );
        try {
          final controller = ref.read(expenseControllerProvider.notifier);
          if (entry != null) {
            await controller.updateEntry(newEntry);
          } else {
            await controller.addExpense(newEntry);
          }
          if (!mounted || !sheetContext.mounted) return;
          Navigator.of(sheetContext).pop();
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                entry != null
                    ? 'expenses_update_success'.tr()
                    : 'expenses_add_success'.tr(),
              ),
            ),
          );
        } catch (_) {
          if (!mounted) return;
          messenger.showSnackBar(SnackBar(content: Text('save_error'.tr())));
        }
      },
    );
  }
}
