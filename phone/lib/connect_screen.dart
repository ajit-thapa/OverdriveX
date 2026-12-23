import 'package:car_link/car_link.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simulated_car/simulated_car.dart';

import 'car_screen.dart';
import 'problem_text.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _link = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Future<void> _pairWithLink() async {
    final PairingLink link;
    try {
      link = PairingLink.parse(_link.text);
    } on FormatException {
      setState(
        () => _error = 'That is not a pairing link. Copy all of it and retry.',
      );
      return;
    }
    await _open(() => _pair(link));
  }

  Future<void> _trySimulatedCar() async {
    SimulatedCar? car;
    try {
      await _open(() async {
        final started = car = await SimulatedCar.start();
        return _pair(started.pairingLink);
      });
    } finally {
      await car?.close();
    }
  }

  static Future<CarClient> _pair(PairingLink link) =>
      CarClient.pair(link, deviceName: 'Phone');

  /// Connects, then shows the car until the person leaves it.
  Future<void> _open(Future<CarClient> Function() connect) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    CarClient? client;
    try {
      client = await connect();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => CarScreen(client: client!)),
      );
      _link.clear();
    } on CarLinkException catch (e) {
      if (mounted) setState(() => _error = problemText(e.problem));
    } finally {
      client?.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Connect to your car', style: text.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Paste the pairing link from the car. Your phone and the '
                    'car must be on the same Wi-Fi.',
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _link,
                    enabled: !_busy,
                    autocorrect: false,
                    enableSuggestions: false,
                    keyboardType: TextInputType.url,
                    onSubmitted: (_) => _pairWithLink(),
                    decoration: InputDecoration(
                      labelText: 'Pairing link',
                      border: const OutlineInputBorder(),
                      errorText: _error,
                      errorMaxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _pairWithLink,
                    child: Text(_busy ? 'Connecting…' : 'Pair'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _busy ? null : _trySimulatedCar,
                    child: const Text('Try a simulated car'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
