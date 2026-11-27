
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:masrofy/core/widgets/date_group_helper.dart';

class IncomeEntryModel {
  final String id;
  final String title;
  final String description;
  final double amount;
  final int month;
  final int year;
  final String category;
  final DateTime? date;

  const IncomeEntryModel({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.month,
    required this.year,
    required this.category,
    this.date,
  });

  DateTime get effectiveDate => date ?? DateTime(year, month);

  /// Key for month-year filtering (e.g. "2026-07")
  String get monthYear => '$year-${month.toString().padLeft(2, '0')}';

  factory IncomeEntryModel.fromMap(String id, Map<String, dynamic> json) {
    final parsedDate = parseFirestoreDate(json['date']);
    return IncomeEntryModel(
      id: id,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? parsedDate?.month ?? DateTime.now().month,
      year: (json['year'] as num?)?.toInt() ?? parsedDate?.year ?? DateTime.now().year,
      category: json['category'] as String? ?? 'other',
      date: parsedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'amount': amount,
      'month': month,
      'year': year,
      'category': category,
      'date': Timestamp.fromDate(effectiveDate),
    };
  }

  IncomeEntryModel copyWith({
    String? id,
    String? title,
    String? description,
    double? amount,
    int? month,
    int? year,
    String? category,
    DateTime? date,
  }) {
    return IncomeEntryModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      month: month ?? this.month,
      year: year ?? this.year,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }
}
