import 'dart:convert';
import 'package:equatable/equatable.dart';

/// Persisted premium-unlock state. Kept separately from ChildrenState so
/// purchases survive even if parents wipe their child data.
class PremiumState extends Equatable {
  /// Any of: pp_premium_monthly, pp_premium_yearly, pp_premium_lifetime
  final String? activeProductId;
  final DateTime? activatedAt;

  const PremiumState({
    this.activeProductId,
    this.activatedAt,
  });

  bool get isPremium => activeProductId != null;
  bool get isLifetime => activeProductId == 'pp_premium_lifetime';
  bool get isSubscription =>
      activeProductId == 'pp_premium_monthly' ||
      activeProductId == 'pp_premium_yearly';

  PremiumState copyWith({String? activeProductId, DateTime? activatedAt}) =>
      PremiumState(
        activeProductId: activeProductId ?? this.activeProductId,
        activatedAt: activatedAt ?? this.activatedAt,
      );

  Map<String, dynamic> toJson() => {
        'activeProductId': activeProductId,
        'activatedAt': activatedAt?.toIso8601String(),
      };

  factory PremiumState.fromJson(Map<String, dynamic> j) => PremiumState(
        activeProductId: j['activeProductId'] as String?,
        activatedAt: j['activatedAt'] == null
            ? null
            : DateTime.tryParse(j['activatedAt'] as String),
      );

  String encode() => jsonEncode(toJson());
  factory PremiumState.decode(String raw) =>
      PremiumState.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  @override
  List<Object?> get props => [activeProductId, activatedAt];
}
