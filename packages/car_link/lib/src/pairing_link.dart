/// What the car shows for a phone to pair with it.
class PairingLink {
  const PairingLink({
    required this.host,
    required this.port,
    required this.code,
    required this.fingerprint,
  });

  /// Reads a link, or throws [FormatException] if any part is missing or wrong.
  factory PairingLink.parse(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || uri.scheme != 'overdrivex' || uri.host != 'pair') {
      throw const FormatException('Not a pairing link');
    }
    final query = uri.queryParameters;
    if (query['v'] != '1') {
      throw const FormatException('Unsupported pairing link version');
    }
    final host = query['host'] ?? '';
    final port = int.tryParse(query['port'] ?? '') ?? 0;
    final code = query['code'] ?? '';
    final fingerprint = (query['fp'] ?? '').toLowerCase();
    if (!_host.hasMatch(host) ||
        port < 1 ||
        port > 65535 ||
        !_code.hasMatch(code) ||
        !_fingerprint.hasMatch(fingerprint)) {
      throw const FormatException('Incomplete pairing link');
    }
    return PairingLink(
      host: host,
      port: port,
      code: code,
      fingerprint: fingerprint,
    );
  }

  static final _host = RegExp(r'^[A-Za-z0-9.:-]{1,253}$');
  static final _code = RegExp(r'^[A-Z2-9]{8}$');
  static final _fingerprint = RegExp(r'^[0-9a-f]{64}$');

  final String host;
  final int port;
  final String code;

  /// SHA-256 of the car's certificate, as lowercase hex.
  final String fingerprint;

  @override
  String toString() => Uri(
    scheme: 'overdrivex',
    host: 'pair',
    queryParameters: {
      'v': '1',
      'host': host,
      'port': '$port',
      'code': code,
      'fp': fingerprint,
    },
  ).toString();
}
