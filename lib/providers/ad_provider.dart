import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/services/ad_service.dart';

/// Singleton ad service. Initialize once in main() with
/// `ref.read(adServiceProvider).initialize()`.
final adServiceProvider = Provider<AdService>((ref) {
  final service = AdService();
  ref.onDispose(service.dispose);
  return service;
});
