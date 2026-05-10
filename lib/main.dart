import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parenting_pulse/app.dart';
import 'package:parenting_pulse/core/services/iap_service.dart';
import 'package:parenting_pulse/core/services/notification_service.dart';
import 'package:parenting_pulse/core/services/storage_service.dart';
import 'package:parenting_pulse/providers/ad_provider.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
import 'package:parenting_pulse/providers/iap_provider.dart';
import 'package:parenting_pulse/providers/milestones_provider.dart';
import 'package:parenting_pulse/providers/storage_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);

  final iap = IapService();
  // fire-and-forget — never block app launch on store handshakes
  iap.initialize().catchError((_) {});

  final container = ProviderContainer(overrides: [
    storageServiceProvider.overrideWithValue(storage),
    iapServiceProvider.overrideWithValue(iap),
  ]);

  // Seed milestone catalog for any children carried over from earlier runs.
  final children = container.read(childrenProvider).all;
  final milestones = container.read(milestonesProvider.notifier);
  for (final c in children) {
    await milestones.ensureCatalogFor(c.id);
  }

  // Initialise AdMob once, fire-and-forget. Safe if user never sees an ad
  // (premium) — the service just does nothing.
  container.read(adServiceProvider).initialize().catchError((_) {});

  // Schedule the 9 pm nightly reflection notification. Fire-and-forget.
  // Permission is requested on first install; the OS may still deny it.
  final notifications = NotificationService();
  notifications.initialize().then((_) async {
    final granted = await notifications.requestPermission();
    if (granted) {
      await notifications.scheduleNightlyReflection();
    }
  }).catchError((_) {});

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ParentingPulseApp(),
    ),
  );
}
