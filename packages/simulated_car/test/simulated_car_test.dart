import 'package:car_link/car_link.dart';
import 'package:simulated_car/simulated_car.dart';
import 'package:test/test.dart';

Matcher fails(CarLinkProblem problem) => throwsA(
  isA<CarLinkException>().having((e) => e.problem, 'problem', problem),
);

PairingLink changed(PairingLink link, {String? code, String? fingerprint}) =>
    PairingLink(
      host: link.host,
      port: link.port,
      code: code ?? link.code,
      fingerprint: fingerprint ?? link.fingerprint,
    );

void main() {
  late SimulatedCar car;

  setUp(() async => car = await SimulatedCar.start());
  tearDown(() => car.close());

  Future<CarClient> pair(PairingLink link) =>
      CarClient.pair(link, deviceName: 'Test phone');

  test('a phone pairs and reads status with a location', () async {
    final client = await pair(car.pairingLink);
    addTearDown(client.close);
    final status = await client.status();
    expect(client.info.simulated, isTrue);
    expect(status.batteryPercent, inInclusiveRange(70, 75));
    expect(status.location?.latitude, closeTo(-33.8568, 0.0001));
  });

  test('a different certificate is refused before the code is sent', () async {
    final link = car.pairingLink;
    await expectLater(
      pair(changed(link, fingerprint: '00' * 32)),
      fails(CarLinkProblem.wrongCar),
    );
    (await pair(link)).close();
  });

  test('a code works once', () async {
    final link = car.pairingLink;
    (await pair(link)).close();
    await expectLater(pair(link), fails(CarLinkProblem.codeInvalid));
  });

  test('five wrong codes lock pairing until a new link', () async {
    final link = car.pairingLink;
    for (var i = 0; i < 5; i++) {
      await expectLater(
        pair(changed(link, code: '22222222')),
        fails(CarLinkProblem.codeInvalid),
      );
    }
    await expectLater(pair(link), fails(CarLinkProblem.pairingLocked));
    (await pair(car.newPairingLink())).close();
  });

  test('a stopped car is unreachable', () async {
    final client = await pair(car.pairingLink);
    addTearDown(client.close);
    await car.close();
    await expectLater(client.status(), fails(CarLinkProblem.unreachable));
  });
}
