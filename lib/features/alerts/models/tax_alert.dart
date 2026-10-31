// lib/features/alerts/models/tax_alert.dart
import 'package:equatable/equatable.dart';

enum AlertCategory { washSale, longTermSoon, lossHarvesting, yearEndDeadline }

class TaxAlert extends Equatable {
  final String id;
  final String title;
  final String date;
  final String description;
  final AlertCategory category;
  final bool isUnread;

  const TaxAlert({
    required this.id,
    required this.title,
    required this.date,
    required this.description,
    required this.category,
    this.isUnread = true,
  });

  TaxAlert copyWith({bool? isUnread}) {
    return TaxAlert(
      id: id,
      title: title,
      date: date,
      description: description,
      category: category,
      isUnread: isUnread ?? this.isUnread,
    );
  }

  @override
  List<Object?> get props => [id, title, date, description, category, isUnread];
}