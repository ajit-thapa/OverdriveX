import 'package:car_link/car_link.dart';

/// Says what went wrong and what to do about it.
String problemText(CarLinkProblem problem) => switch (problem) {
  CarLinkProblem.unreachable =>
    'The car did not answer. Check that it is awake and on the same Wi-Fi.',
  CarLinkProblem.wrongCar =>
    'This is not the car that made the link. Get a new link from the car.',
  CarLinkProblem.codeInvalid =>
    'This link was already used or has expired. Get a new link from the car.',
  CarLinkProblem.pairingLocked =>
    'Too many wrong codes. Get a new link from the car.',
  CarLinkProblem.notPaired =>
    'The car no longer knows this phone. Pair it again.',
  CarLinkProblem.unsupportedVersion =>
    'The car app and this app are different versions. Update both.',
  CarLinkProblem.badAnswer =>
    'The car sent an answer this app does not understand. Update both apps.',
};
