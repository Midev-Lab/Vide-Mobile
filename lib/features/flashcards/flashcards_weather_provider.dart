import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class FlashcardsWeather {
  const FlashcardsWeather({
    required this.temperature,
    required this.location,
  });

  final String temperature;
  final String location;
}

final flashcardsWeatherProvider = Provider<FlashcardsWeather>(
  (ref) => const FlashcardsWeather(
    temperature: '25°C',
    location: 'Osogbo',
  ),
);
