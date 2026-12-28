import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class FocusTimerWeather {
  const FocusTimerWeather({
    required this.temperature,
    required this.location,
  });

  final String temperature;
  final String location;
}

final focusTimerWeatherProvider = Provider<FocusTimerWeather>(
  (ref) => const FocusTimerWeather(
    temperature: '25°C',
    location: 'Osogbo',
  ),
);
