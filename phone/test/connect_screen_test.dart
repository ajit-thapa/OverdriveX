import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overdrive_phone/main.dart';

void main() {
  testWidgets('explains a link that is not a pairing link', (tester) async {
    await tester.pumpWidget(const OverdriveApp());
    await tester.enterText(find.byType(TextField), 'https://example.com');
    await tester.tap(find.text('Pair'));
    await tester.pump();
    expect(find.textContaining('not a pairing link'), findsOneWidget);
  });
}
