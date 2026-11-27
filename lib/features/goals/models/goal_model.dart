import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:masrofy/core/widgets/date_group_helper.dart';

class GoalModel {
  final String id;
  final String title;
  final double current;
  final double target;
  final DateTime? date;

  GoalModel({
    required this.id,
    required this.title,
    required this.current,
    required this.target,
    this.date,
  }) {
    if (!target.isFinite || target <= 0) {
      throw ArgumentError.value(target, 'target', 'Must be greater than zero');
    }
  }

  DateTime get effectiveDate => date ?? DateTime.now();
  double get progress => target <= 0 ? 0 : (current / target).clamp(0.0, 1.0);
  int get percentage => (progress * 100).round();
  bool get isActive => current < target;
  factory GoalModel.fromMap(String id, Map<String, dynamic> json) {
    return GoalModel(
      id: id,
      title: json['title'] as String? ?? '',
      current: (json['current'] as num?)?.toDouble() ?? 0.0,
      target: (json['target'] as num?)?.toDouble() ?? 0.0,
      date: parseFirestoreDate(json['date']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'current': current,
      'target': target,
      'date': Timestamp.fromDate(effectiveDate),
    };
  }
}
