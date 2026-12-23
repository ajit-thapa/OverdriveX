import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'messages.dart';
import 'pairing_link.dart';

enum CarLinkProblem {
  /// The car did not answer.
  unreachable,

  /// Something answered, but not with the certificate in the pairing link.
  wrongCar,
  codeInvalid,
  pairingLocked,

  /// The car no longer accepts this phone's token.
  notPaired,

  /// The car speaks a contract version this app does not know.
  unsupportedVersion,

  /// The car answered with something outside the contract.
  badAnswer,
}

class CarLinkException implements Exception {
  const CarLinkException(this.problem);

  final CarLinkProblem problem;

  @override
  String toString() => 'CarLinkException(${problem.name})';
}

/// A paired connection to one car.
class CarClient {
  CarClient._(this._http, this._link, this._token, this.info);

  static const _timeout = Duration(seconds: 8);

  /// The contract's messages are tiny, so anything larger is not the car.
  static const _maxAnswerBytes = 256 * 1024;

  final HttpClient _http;
  final PairingLink _link;
  final String _token;
  final CarInfo info;

  static Future<CarClient> pair(
    PairingLink link, {
    required String deviceName,
  }) async {
    // Trusting no roots sends every certificate to the callback, so the
    // fingerprint is the only way in.
    final http = HttpClient(context: SecurityContext(withTrustedRoots: false))
      ..connectionTimeout = _timeout
      ..findProxy = ((_) => 'DIRECT')
      ..badCertificateCallback = (certificate, _, _) =>
          sha256.convert(certificate.der).toString() == link.fingerprint;
    try {
      final info = await _read(http, link, 'GET', '/v1/info', CarInfo.fromJson);
      if (info.contractVersion != contractVersion) {
        throw const CarLinkException(CarLinkProblem.unsupportedVersion);
      }
      final paired = await _read(
        http,
        link,
        'POST',
        '/v1/pair',
        PairResponse.fromJson,
        body: PairRequest(code: link.code, deviceName: deviceName).toJson(),
      );
      return CarClient._(http, link, paired.token, info);
    } catch (_) {
      http.close(force: true);
      rethrow;
    }
  }

  Future<CarStatus> status() => _read(
    _http,
    _link,
    'GET',
    '/v1/status',
    CarStatus.fromJson,
    token: _token,
  );

  void close() => _http.close(force: true);

  static Future<T> _read<T>(
    HttpClient http,
    PairingLink link,
    String method,
    String path,
    T Function(Map<String, Object?>) parse, {
    Map<String, Object?>? body,
    String? token,
  }) async {
    try {
      return await _send(
        http,
        link,
        method,
        path,
        parse,
        body,
        token,
      ).timeout(_timeout);
    } on HandshakeException {
      throw const CarLinkException(CarLinkProblem.wrongCar);
    } on IOException {
      throw const CarLinkException(CarLinkProblem.unreachable);
    } on TimeoutException {
      throw const CarLinkException(CarLinkProblem.unreachable);
    } on FormatException {
      throw const CarLinkException(CarLinkProblem.badAnswer);
    } on TypeError {
      throw const CarLinkException(CarLinkProblem.badAnswer);
    }
  }

  static Future<T> _send<T>(
    HttpClient http,
    PairingLink link,
    String method,
    String path,
    T Function(Map<String, Object?>) parse,
    Map<String, Object?>? body,
    String? token,
  ) async {
    final request = await http.openUrl(
      method,
      Uri(scheme: 'https', host: link.host, port: link.port, path: path),
    );
    request.followRedirects = false;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
      if (bytes.length > _maxAnswerBytes) {
        throw const CarLinkException(CarLinkProblem.badAnswer);
      }
    }
    switch (response.statusCode) {
      case HttpStatus.ok:
        return parse(jsonDecode(utf8.decode(bytes)) as Map<String, Object?>);
      case HttpStatus.unauthorized:
        throw const CarLinkException(CarLinkProblem.notPaired);
      case HttpStatus.forbidden:
        throw const CarLinkException(CarLinkProblem.codeInvalid);
      case HttpStatus.tooManyRequests:
        throw const CarLinkException(CarLinkProblem.pairingLocked);
      default:
        throw const CarLinkException(CarLinkProblem.badAnswer);
    }
  }
}
