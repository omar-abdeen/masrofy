import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/utils/amount_parser.dart';
import 'package:masrofy/features/income/controller/income_controller.dart';
import 'package:masrofy/features/income/data/income_entry_model.dart';
import 'package:masrofy/features/income/view/widgets/income_form_sheet.dart';

class AddIncomeBottomSheet {
  const AddIncomeBottomSheet._();

  static void show(BuildContext context, {IncomeEntryModel? entry}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddIncomeSheet(entry: entry),
    );
  }
}

class _AddIncomeSheet extends ConsumerStatefulWidget {
  const _AddIncomeSheet({this.entry});

  final IncomeEntryModel? entry;

  @override
  ConsumerState<_AddIncomeSheet> createState() => _AddIncomeSheetState();
}

class _AddIncomeSheetState extends ConsumerState<_AddIncomeSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  late String _category;
  late int _month;
  late int _year;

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
    _category = entry?.category ?? 'salary';
    _month = entry?.month ?? DateTime.now().month;
    _year = entry?.year ?? DateTime.now().year;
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
    return IncomeFormSheet(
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
                    .read(incomeControllerProvider.notifier)
                    .deleteEntry(entry.id);
                if (!mounted || !sheetContext.mounted) return;
                Navigator.of(sheetContext).pop();
                messenger.showSnackBar(
                  SnackBar(content: Text('income_delete_success'.tr())),
                );
              } catch (error, stackTrace) {
                debugPrint('Failed to delete income entry: $error');
                debugPrintStack(stackTrace: stackTrace);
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
            SnackBar(content: Text('income_validation_error'.tr())),
          );
          return;
        }
        final newEntry = IncomeEntryModel(
          id: entry?.id ?? '',
          title: title,
          description: _descriptionController.text.trim(),
          amount: amount,
          month: _month,
          year: _year,
          category: _category,
          date: entry?.date ?? DateTime.now(),
        );
        try {
          final controller = ref.read(incomeControllerProvider.notifier);
          if (entry != null) {
            await controller.updateEntry(newEntry);
          } else {
            await controller.addEntry(newEntry);
          }
          if (!mounted || !sheetContext.mounted) return;
          Navigator.of(sheetContext).pop();
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                entry != null
                    ? 'income_update_success'.tr()
                    : 'income_add_success'.tr(),
              ),
            ),
          );
        } catch (error, stackTrace) {
          debugPrint('Failed to save income entry: $error');
          debugPrintStack(stackTrace: stackTrace);
          if (!mounted) return;
          messenger.showSnackBar(SnackBar(content: Text('save_error'.tr())));
        }
      },
    );
  }
}
