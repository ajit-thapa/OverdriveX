import 'dart:convert';
import 'dart:io';

import 'package:car_link/car_link.dart';
import 'package:test/test.dart';

Map<String, Object?> example(String name) =>
    jsonDecode(File('../../contract/examples/$name.json').readAsStringSync())
        as Map<String, Object?>;

void main() {
  group('contract examples survive a round trip', () {
    final cases = <String, Object? Function(Map<String, Object?>)>{
      'info': (json) => CarInfo.fromJson(json).toJson(),
      'pair-request': (json) => PairRequest.fromJson(json).toJson(),
      'pair-response': (json) => PairResponse.fromJson(json).toJson(),
      'status': (json) => CarStatus.fromJson(json).toJson(),
      'status-unknown': (json) => CarStatus.fromJson(json).toJson(),
    };
    cases.forEach((name, roundTrip) {
      test(name, () => expect(roundTrip(example(name)), example(name)));
    });
  });

  test('unknown fields and values are tolerated', () {
    final status = CarStatus.fromJson({
      ...example('status'),
      'power': 'hovering',
      'recording': 'paused',
      'newField': 1,
    });
    expect(status.power, CarPower.unknown);
    expect(status.recording, RecordingState.unavailable);
  });

  group('pairing link', () {
    final good = PairingLink(
      host: '192.168.1.20',
      port: 8443,
      code: '7KQ2M9XA',
      fingerprint: 'ab' * 32,
    ).toString();

    test('survives a round trip', () {
      expect(PairingLink.parse('  $good\n').toString(), good);
    });

    test('rejects broken links', () {
      final broken = [
        '',
        'https://example.com',
        good.replaceFirst('v=1', 'v=2'),
        good.replaceFirst('port=8443', 'port=99999'),
        good.replaceFirst('7KQ2M9XA', 'short'),
        good.replaceFirst('abab', 'zz'),
        good.replaceFirst('192.168.1.20', 'evil%2Fpath'),
      ];
      for (final link in broken) {
        expect(() => PairingLink.parse(link), throwsFormatException);
      }
    });
  });
}
