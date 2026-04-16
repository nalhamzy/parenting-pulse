import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parenting_pulse/app.dart';
import 'package:parenting_pulse/core/services/storage_service.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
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

  final container = ProviderContainer(overrides: [
    storageServiceProvider.overrideWithValue(storage),
  ]);

  // Ensure milestone catalog is seeded for any existing children.
  final children = container.read(childrenProvider).all;
  final milestones = container.read(milestonesProvider.notifier);
  for (final c in children) {
    await milestones.ensureCatalogFor(c.id);
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ParentingPulseApp(),
    ),
  );
}
