import 'dart:async';

import 'package:car_link/car_link.dart';
import 'package:material_ui/material_ui.dart';

import 'problem_text.dart';

/// Shows one car's status, refreshed while the app is on screen.
class CarScreen extends StatefulWidget {
  const CarScreen({super.key, required this.client});

  final CarClient client;

  @override
  State<CarScreen> createState() => _CarScreenState();
}

class _CarScreenState extends State<CarScreen> {
  static const _refreshEvery = Duration(seconds: 5);

  late final AppLifecycleListener _lifecycle;
  Timer? _next;
  bool _reading = false;
  bool _visible = true;
  CarStatus? _status;
  String? _error;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _visible = false;
        _next?.cancel();
      },
      onShow: () {
        _visible = true;
        _refresh();
      },
    );
    _refresh();
  }

  @override
  void dispose() {
    _next?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_reading) return;
    _reading = true;
    _next?.cancel();
    try {
      final status = await widget.client.status();
      if (!mounted) return;
      setState(() {
        _status = status;
        _error = null;
      });
    } on CarLinkException catch (e) {
      if (!mounted) return;
      setState(() => _error = problemText(e.problem));
    } finally {
      _reading = false;
      if (mounted && _visible) _next = Timer(_refreshEvery, _refresh);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final error = _error;
    return Scaffold(
      appBar: AppBar(title: Text(widget.client.info.carName)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.client.info.simulated)
                const _Notice('Simulated car. These values are made up.'),
              if (error != null) _Notice(error, isError: true),
              if (status != null)
                ..._readings(context, status)
              else if (error == null)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _readings(BuildContext context, CarStatus status) {
    final location = status.location;
    final volts = status.auxBatteryVolts;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _with(status.batteryPercent, '%'),
              style: Theme.of(context).textTheme.displayLarge,
            ),
            Text(
              '${_with(status.rangeKm, ' km')} range, '
              '${switch (status.charging) {
                true => 'charging',
                false => 'not charging',
                null => 'charging unknown',
              }}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
      _Reading('Power', switch (status.power) {
        CarPower.on => 'On',
        CarPower.off => 'Off',
        CarPower.unknown => 'Unknown',
      }),
      _Reading('Recording', switch (status.recording) {
        RecordingState.recording => 'Recording',
        RecordingState.idle => 'Not recording',
        RecordingState.unavailable => 'Unavailable',
      }),
      _Reading(
        '12 V battery',
        volts == null ? 'Unknown' : '${volts.toStringAsFixed(1)} V',
      ),
      _Reading(
        'Location',
        location == null
            ? 'Unknown'
            : '${location.latitude.toStringAsFixed(5)}, '
                  '${location.longitude.toStringAsFixed(5)}\n'
                  'Seen at ${_clock(location.observedAt)}',
      ),
      _Reading('Updated', _clock(status.observedAt)),
    ];
  }

  static String _with(int? value, String unit) =>
      value == null ? 'Unknown' : '$value$unit';

  static String _clock(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    final local = time.toLocal();
    return '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }
}

class _Reading extends StatelessWidget {
  const _Reading(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    trailing: Text(
      value,
      textAlign: TextAlign.end,
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice(this.text, {this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isError ? colors.errorContainer : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isError ? colors.onErrorContainer : colors.onSurface,
        ),
      ),
    );
  }
}
