import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:basic_utils/basic_utils.dart';
import 'package:car_link/car_link.dart';
import 'package:crypto/crypto.dart' show sha256;

/// Serves the car contract with made-up values.
class SimulatedCar {
  SimulatedCar._(this._server, this._host, this._fingerprint, this._now) {
    newPairingLink();
    _server.listen(_answer);
  }

  static const _maxWrongCodes = 5;
  static const _maxRequestBytes = 4 * 1024;

  /// Letters and digits that are hard to misread.
  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static final _random = Random.secure();

  final HttpServer _server;
  final String _host;
  final String _fingerprint;
  final DateTime Function() _now;
  final _tokens = <String>{};
  late PairingLink _link;
  bool _codeUsed = false;
  int _wrongCodes = 0;

  /// The link to pair with. It works once.
  PairingLink get pairingLink => _link;

  /// Starts a car that phones reach at [host]. By default only this device can.
  static Future<SimulatedCar> start({
    String host = '127.0.0.1',
    int port = 0,
    DateTime Function() now = DateTime.now,
  }) async {
    final keys = CryptoUtils.generateEcKeyPair();
    final privateKey = keys.privateKey as ECPrivateKey;
    final request = X509Utils.generateEccCsrPem(
      {'CN': 'Simulated car'},
      privateKey,
      keys.publicKey as ECPublicKey,
    );
    final certificate = X509Utils.generateSelfSignedCertificate(
      privateKey,
      request,
      3650,
    );
    final context = SecurityContext(withTrustedRoots: false)
      ..useCertificateChainBytes(utf8.encode(certificate))
      ..usePrivateKeyBytes(
        utf8.encode(CryptoUtils.encodeEcPrivateKeyToPem(privateKey)),
      );
    final server = await HttpServer.bindSecure(
      host == '127.0.0.1'
          ? InternetAddress.loopbackIPv4
          : InternetAddress.anyIPv4,
      port,
      context,
    );
    final der = CryptoUtils.getBytesFromPEMString(certificate);
    return SimulatedCar._(server, host, sha256.convert(der).toString(), now);
  }

  /// Replaces the pairing code and clears the wrong-code lock.
  PairingLink newPairingLink() {
    _codeUsed = false;
    _wrongCodes = 0;
    return _link = PairingLink(
      host: _host,
      port: _server.port,
      code: List.generate(
        8,
        (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
      ).join(),
      fingerprint: _fingerprint,
    );
  }

  Future<void> close() => _server.close(force: true);

  CarInfo get info => const CarInfo(
    contractVersion: contractVersion,
    carName: 'Simulated Sealion 7',
    simulated: true,
  );

  /// Parked by Sydney Harbour, with the battery easing down and back up so
  /// that a refresh is visible.
  CarStatus status() {
    final now = _now().toUtc();
    final percent = 70 + (now.second ~/ 10);
    return CarStatus(
      observedAt: now,
      power: CarPower.off,
      batteryPercent: percent,
      rangeKm: (percent * 4.7).round(),
      charging: false,
      auxBatteryVolts: 12.8,
      recording: RecordingState.idle,
      location: CarLocation(
        latitude: -33.8568,
        longitude: 151.2153,
        accuracyMeters: 6,
        observedAt: now,
      ),
    );
  }

  Future<void> _answer(HttpRequest request) async {
    try {
      final (code, body) = await _route(request);
      request.response
        ..statusCode = code
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(body));
      await request.response.close();
    } on IOException {
      // The phone went away before the answer was sent.
    }
  }

  Future<(int, Map<String, Object?>)> _route(HttpRequest request) async {
    switch ((request.method, request.uri.path)) {
      case ('GET', '/v1/info'):
        return (HttpStatus.ok, info.toJson());
      case ('POST', '/v1/pair'):
        return _pair(request);
      case ('GET', '/v1/status'):
        final header = request.headers.value(HttpHeaders.authorizationHeader);
        if (header == null ||
            !header.startsWith('Bearer ') ||
            !_tokens.contains(header.substring(7))) {
          return (HttpStatus.unauthorized, _error('not_paired'));
        }
        return (HttpStatus.ok, status().toJson());
      default:
        return (HttpStatus.notFound, _error('not_found'));
    }
  }

  Future<(int, Map<String, Object?>)> _pair(HttpRequest request) async {
    final PairRequest wanted;
    try {
      final bytes = <int>[];
      await for (final chunk in request) {
        bytes.addAll(chunk);
        if (bytes.length > _maxRequestBytes) {
          return (HttpStatus.badRequest, _error('bad_request'));
        }
      }
      wanted = PairRequest.fromJson(
        jsonDecode(utf8.decode(bytes)) as Map<String, Object?>,
      );
    } on FormatException {
      return (HttpStatus.badRequest, _error('bad_request'));
    } on TypeError {
      return (HttpStatus.badRequest, _error('bad_request'));
    }
    if (wanted.deviceName.isEmpty || wanted.deviceName.length > 64) {
      return (HttpStatus.badRequest, _error('bad_request'));
    }
    if (_wrongCodes >= _maxWrongCodes) {
      return (HttpStatus.tooManyRequests, _error('pairing_locked'));
    }
    if (_codeUsed || wanted.code != _link.code) {
      _wrongCodes++;
      return (HttpStatus.forbidden, _error('pairing_code_invalid'));
    }
    _codeUsed = true;
    final token = base64Url.encode(
      List.generate(32, (_) => _random.nextInt(256)),
    );
    _tokens.add(token);
    return (
      HttpStatus.ok,
      PairResponse(token: token, carName: info.carName).toJson(),
    );
  }

  static Map<String, Object?> _error(String name) => {'error': name};
}
