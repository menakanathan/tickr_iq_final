// lib/features/tax_preview/bloc/tax_preview_event.dart
import 'package:equatable/equatable.dart';
import '../../settings/models/tax_profile.dart';

abstract class TaxPreviewEvent extends Equatable {
  const TaxPreviewEvent();
  @override
  List<Object?> get props => [];
}

class CalculateSaleTax extends TaxPreviewEvent {
  final String ticker;
  final double shares;
  final double currentPrice;

  const CalculateSaleTax({
    required this.ticker,
    required this.shares,
    required this.currentPrice,
  });

  @override
  List<Object?> get props => [ticker, shares, currentPrice];
}

class TaxProfileChanged extends TaxPreviewEvent {
  final TaxProfile profile;

  const TaxProfileChanged(this.profile);

  @override
  List<Object?> get props => [profile];
}