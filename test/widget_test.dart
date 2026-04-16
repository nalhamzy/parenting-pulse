import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parenting_pulse/app.dart';
import 'package:parenting_pulse/core/services/storage_service.dart';
import 'package:parenting_pulse/providers/storage_provider.dart';

void main() {
  testWidgets('App boots to empty-state home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
        child: const ParentingPulseApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Your parenting pulse'), findsOneWidget);
  });
}
