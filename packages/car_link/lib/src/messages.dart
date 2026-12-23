const contractVersion = 1;

enum CarPower {
  on,
  off,
  unknown;

  static CarPower parse(Object? value) =>
      values.asNameMap()[value] ?? CarPower.unknown;
}

enum RecordingState {
  recording,
  idle,
  unavailable;

  static RecordingState parse(Object? value) =>
      values.asNameMap()[value] ?? RecordingState.unavailable;
}

class CarInfo {
  const CarInfo({
    required this.contractVersion,
    required this.carName,
    required this.simulated,
  });

  factory CarInfo.fromJson(Map<String, Object?> json) => CarInfo(
    contractVersion: json['contractVersion'] as int,
    carName: json['carName'] as String,
    simulated: json['simulated'] as bool,
  );

  final int contractVersion;
  final String carName;
  final bool simulated;

  Map<String, Object?> toJson() => {
    'contractVersion': contractVersion,
    'carName': carName,
    'simulated': simulated,
  };
}

class PairRequest {
  const PairRequest({required this.code, required this.deviceName});

  factory PairRequest.fromJson(Map<String, Object?> json) => PairRequest(
    code: json['code'] as String,
    deviceName: json['deviceName'] as String,
  );

  final String code;
  final String deviceName;

  Map<String, Object?> toJson() => {'code': code, 'deviceName': deviceName};
}

class PairResponse {
  const PairResponse({required this.token, required this.carName});

  factory PairResponse.fromJson(Map<String, Object?> json) => PairResponse(
    token: json['token'] as String,
    carName: json['carName'] as String,
  );

  final String token;
  final String carName;

  Map<String, Object?> toJson() => {'token': token, 'carName': carName};
}

class CarLocation {
  const CarLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.observedAt,
  });

  factory CarLocation.fromJson(Map<String, Object?> json) => CarLocation(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    accuracyMeters: (json['accuracyMeters'] as num?)?.toDouble(),
    observedAt: DateTime.parse(json['observedAt'] as String).toUtc(),
  );

  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final DateTime observedAt;

  Map<String, Object?> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'accuracyMeters': accuracyMeters,
    'observedAt': _time(observedAt),
  };
}

/// The car's latest readings. A null value means the car could not read it.
class CarStatus {
  const CarStatus({
    required this.observedAt,
    required this.power,
    required this.recording,
    this.batteryPercent,
    this.rangeKm,
    this.charging,
    this.auxBatteryVolts,
    this.location,
  });

  factory CarStatus.fromJson(Map<String, Object?> json) => CarStatus(
    observedAt: DateTime.parse(json['observedAt'] as String).toUtc(),
    power: CarPower.parse(json['power']),
    batteryPercent: json['batteryPercent'] as int?,
    rangeKm: json['rangeKm'] as int?,
    charging: json['charging'] as bool?,
    auxBatteryVolts: (json['auxBatteryVolts'] as num?)?.toDouble(),
    recording: RecordingState.parse(json['recording']),
    location: switch (json['location']) {
      final Map<String, Object?> value => CarLocation.fromJson(value),
      _ => null,
    },
  );

  final DateTime observedAt;
  final CarPower power;
  final int? batteryPercent;
  final int? rangeKm;
  final bool? charging;
  final double? auxBatteryVolts;
  final RecordingState recording;
  final CarLocation? location;

  Map<String, Object?> toJson() => {
    'observedAt': _time(observedAt),
    'power': power.name,
    'batteryPercent': batteryPercent,
    'rangeKm': rangeKm,
    'charging': charging,
    'auxBatteryVolts': auxBatteryVolts,
    'recording': recording.name,
    'location': location?.toJson(),
  };
}

/// ISO 8601 in UTC, without the fraction when it is zero.
String _time(DateTime value) =>
    value.toUtc().toIso8601String().replaceFirst('.000Z', 'Z');
