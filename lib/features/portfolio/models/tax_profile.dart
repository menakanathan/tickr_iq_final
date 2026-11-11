import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class TaxProfile extends Equatable {
  final String homeState;
  final double stateCapitalGainsRate;
  final bool autoDetectLocation;
  final DateTime? updatedAt;

  const TaxProfile({
    required this.homeState,
    required this.stateCapitalGainsRate,
    this.autoDetectLocation = true,
    this.updatedAt,
  });

  factory TaxProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TaxProfile(
      homeState: data['homeState'] as String? ?? 'California',
      stateCapitalGainsRate: (data['stateCapitalGainsRate'] as num?)?.toDouble() ?? 0.1330,
      autoDetectLocation: data['autoDetectLocation'] as bool? ?? true,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'homeState': homeState,
      'stateCapitalGainsRate': stateCapitalGainsRate,
      'autoDetectLocation': autoDetectLocation,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  TaxProfile copyWith({
    String? homeState,
    double? stateCapitalGainsRate,
    bool? autoDetectLocation,
  }) {
    return TaxProfile(
      homeState: homeState ?? this.homeState,
      stateCapitalGainsRate: stateCapitalGainsRate ?? this.stateCapitalGainsRate,
      autoDetectLocation: autoDetectLocation ?? this.autoDetectLocation,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [homeState, stateCapitalGainsRate, autoDetectLocation, updatedAt];
}