import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:masrofy/core/widgets/date_group_helper.dart';

class DebtModel {
  final String id;
  final String title;
  final String creditor;
  final double totalAmount;
  final double paidAmount;
  final DateTime? date;

  const DebtModel({
    required this.id,
    required this.title,
    required this.creditor,
    required this.totalAmount,
    required this.paidAmount,
    this.date,
  });

  DateTime get effectiveDate => date ?? DateTime.now();

  double get remainingAmount =>
      (totalAmount - paidAmount).clamp(0.0, double.infinity);

  double get progress =>
      totalAmount <= 0 ? 0 : (paidAmount / totalAmount).clamp(0.0, 1.0);

  int get percentage => (progress * 100).round();

  bool get isPaid => remainingAmount <= 0;

  factory DebtModel.fromMap(String id, Map<String, dynamic> json) {
    return DebtModel(
      id: id,
      title: json['title'] as String? ?? '',
      creditor: json['creditor'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      date: parseFirestoreDate(json['date']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'creditor': creditor,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'date': Timestamp.fromDate(effectiveDate),
    };
  }
}
