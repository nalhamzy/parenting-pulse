import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parenting_pulse/app.dart';
import 'package:parenting_pulse/core/services/iap_service.dart';
import 'package:parenting_pulse/core/services/storage_service.dart';
import 'package:parenting_pulse/providers/iap_provider.dart';
import 'package:parenting_pulse/providers/storage_provider.dart';

class _FakeIap implements IapService {
  @override
  Future<void> initialize() async {}
  @override
  set onPurchaseSuccess(void Function(String productId) _) {}
  @override
  Future<List<IapProduct>> loadProducts() async => const [];
  @override
  Future<bool> buy(String productId) async => false;
  @override
  Future<void> restore() async {}
  @override
  bool isActive(String productId) => false;
}

void main() {
  testWidgets('App boots to empty-state home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          iapServiceProvider.overrideWithValue(_FakeIap()),
        ],
        child: const ParentingPulseApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Your parenting pulse'), findsOneWidget);
  });
}
