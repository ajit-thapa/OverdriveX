import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:overdrive_phone/main.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pairs with the simulated car and shows its status', (
    tester,
  ) async {
    await tester.pumpWidget(const OverdriveApp());
    await tester.tap(find.text('Try a simulated car'));

    final location = find.textContaining('-33.85680, 151.21530');
    for (var i = 0; i < 100 && location.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Simulated Sealion 7'), findsOneWidget);
    expect(find.textContaining('km range, not charging'), findsOneWidget);
    expect(location, findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    if (Platform.isAndroid) {
      await binding.convertFlutterSurfaceToImage();
      await tester.pump();
    }
    await binding.takeScreenshot('car-status-${Platform.operatingSystem}');
  });
}
