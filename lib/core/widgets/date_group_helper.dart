import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';

DateTime? parseFirestoreDate(dynamic dateVal) {
  if (dateVal is Timestamp) {
    return dateVal.toDate();
  } else if (dateVal is String) {
    return DateTime.tryParse(dateVal);
  } else if (dateVal is int) {
    return DateTime.fromMillisecondsSinceEpoch(dateVal);
  }
  return null;
}

bool isSameCalendarDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String formatDateGroupLabel(BuildContext context, DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final checkDate = DateTime(date.year, date.month, date.day);

  if (checkDate == today) {
    return 'today'.tr();
  } else if (checkDate == yesterday) {
    return 'yesterday'.tr();
  } else {
    return DateFormat(
      'd MMMM yyyy',
      context.locale.languageCode,
    ).format(date);
  }
}

String formatTimeLabel(BuildContext context, DateTime date) {
  return DateFormat('jm', context.locale.languageCode).format(date);
}

Map<String, List<T>> groupItemsByDate<T>(
  BuildContext context,
  List<T> items,
  DateTime Function(T item) getDate,
) {
  final sorted = [...items]
    ..sort((a, b) => getDate(b).compareTo(getDate(a)));
  final Map<String, List<T>> grouped = {};
  for (final item in sorted) {
    final label = formatDateGroupLabel(context, getDate(item));
    grouped.putIfAbsent(label, () => []).add(item);
  }
  return grouped;
}

class DateFilterBar extends StatelessWidget {
  const DateFilterBar({
    super.key,
    required this.selectedDate,
    required this.accentColor,
    required this.onDateChanged,
  });

  final DateTime? selectedDate;
  final Color accentColor;
  final ValueChanged<DateTime?> onDateChanged;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
      locale: context.locale,
    );
    if (picked != null) {
      onDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final hasDate = selectedDate != null;
    final label = hasDate
        ? DateFormat('d MMMM yyyy', context.locale.languageCode)
            .format(selectedDate!)
        : 'filter_by_date'.tr();

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Wrap(
        spacing: AppSizes.s,
        runSpacing: AppSizes.s,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          InkWell(
            onTap: () => _pickDate(context),
            borderRadius: BorderRadius.circular(AppSizes.rM),
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: hasDate
                    ? accentColor.withValues(alpha: 0.12)
                    : (isDark ? AppColors.cardDark : AppColors.grey100),
                borderRadius: BorderRadius.circular(AppSizes.rM),
                border: Border.all(
                  color: hasDate
                      ? accentColor
                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: AppSizes.iconS,
                    color: hasDate
                        ? accentColor
                        : (isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight),
                  ),
                  AppSizes.xs.horizontalSpace,
                  Flexible(
                    child: Text(
                      label,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: hasDate
                            ? accentColor
                            : (isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight),
                        fontWeight: hasDate ? FontWeight.bold : FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (hasDate)
            InkWell(
              onTap: () => onDateChanged(null),
              borderRadius: BorderRadius.circular(AppSizes.rM),
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.grey100,
                  borderRadius: BorderRadius.circular(AppSizes.rM),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.close_rounded,
                      size: AppSizes.iconS,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    4.horizontalSpace,
                    Text(
                      'clear_date_filter'.tr(),
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
