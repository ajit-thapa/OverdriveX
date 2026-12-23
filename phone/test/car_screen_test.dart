import 'package:car_link/car_link.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overdrive_phone/car_screen.dart';
import 'package:overdrive_phone/main.dart';

class FakeClient implements CarClient {
  FakeClient(this.answer);

  Future<CarStatus> Function() answer;
  int reads = 0;

  @override
  final info = const CarInfo(
    contractVersion: 1,
    carName: 'Test car',
    simulated: false,
  );

  @override
  Future<CarStatus> status() {
    reads++;
    return answer();
  }

  @override
  void close() {}
}

final _known = CarStatus(
  observedAt: DateTime.utc(2026, 12, 24),
  power: CarPower.on,
  batteryPercent: 64,
  rangeKm: 300,
  charging: true,
  auxBatteryVolts: 13.94,
  recording: RecordingState.recording,
  location: CarLocation(
    latitude: -33.8568,
    longitude: 151.2153,
    accuracyMeters: null,
    observedAt: DateTime.utc(2026, 12, 24),
  ),
);

void main() {
  Future<void> show(WidgetTester tester, FakeClient client) async {
    await tester.pumpWidget(OverdriveApp(home: CarScreen(client: client)));
    await tester.pump();
  }

  testWidgets('shows the readings', (tester) async {
    await show(tester, FakeClient(() async => _known));
    expect(find.text('64%'), findsOneWidget);
    expect(find.text('300 km range, charging'), findsOneWidget);
    expect(find.text('13.9 V'), findsOneWidget);
    expect(find.textContaining('-33.85680, 151.21530'), findsOneWidget);
  });

  testWidgets('says unknown instead of zero', (tester) async {
    await show(
      tester,
      FakeClient(
        () async => CarStatus(
          observedAt: DateTime.utc(2026, 12, 24),
          power: CarPower.unknown,
          recording: RecordingState.unavailable,
        ),
      ),
    );
    expect(find.text('Unknown'), findsNWidgets(4));
    expect(find.text('Unknown range, charging unknown'), findsOneWidget);
  });

  testWidgets('keeps the last readings when the car stops answering', (
    tester,
  ) async {
    final client = FakeClient(() async => _known);
    await show(tester, client);
    client.answer = () async =>
        throw const CarLinkException(CarLinkProblem.unreachable);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(client.reads, 2);
    expect(find.text('64%'), findsOneWidget);
    expect(find.textContaining('did not answer'), findsOneWidget);
  });
}
