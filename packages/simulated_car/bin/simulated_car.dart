import 'dart:io';

import 'package:simulated_car/simulated_car.dart';

Future<void> main(List<String> arguments) async {
  var host = '127.0.0.1';
  if (arguments.length == 2 && arguments.first == '--host') {
    host = arguments.last;
  } else if (arguments.isNotEmpty) {
    stderr.writeln('Usage: simulated_car [--host <address of this computer>]');
    exitCode = 64;
    return;
  }
  final car = await SimulatedCar.start(host: host, port: 8443);
  stdout
    ..writeln('Simulated car is running. Paste this link into the phone app:')
    ..writeln(car.pairingLink)
    ..writeln('The link works once. Press Enter for a new one.');
  await for (final _ in stdin) {
    stdout.writeln(car.newPairingLink());
  }
}
