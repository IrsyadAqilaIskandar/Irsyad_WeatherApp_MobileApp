import 'package:flutter/material.dart';

class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;
  final int visibility;
  final String description;
  final String mainCondition;
  final int weatherId;
  final int sunrise;
  final int sunset;
  final int pressure;
  final double lon;
  final double lat;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.description,
    required this.mainCondition,
    required this.weatherId,
    required this.sunrise,
    required this.sunset,
    required this.pressure,
    required this.lon,
    required this.lat,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'] ?? '',
      country: json['sys']['country'] ?? '',
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      visibility: json['visibility'] ?? 0,
      description: json['weather'][0]['description'] ?? '',
      mainCondition: json['weather'][0]['main'] ?? '',
      weatherId: json['weather'][0]['id'] ?? 800,
      sunrise: json['sys']['sunrise'] ?? 0,
      sunset: json['sys']['sunset'] ?? 0,
      pressure: json['main']['pressure'] ?? 0,
      lon: (json['coord']['lon'] as num).toDouble(),
      lat: (json['coord']['lat'] as num).toDouble(),
    );
  }
}

// Weather condition categories
enum WeatherCondition {
  thunderstorm,
  drizzle,
  rain,
  snow,
  atmosphere, // mist, smoke, haze, dust, fog, sand, ash, squall, tornado
  clearDay,
  clearNight,
  cloudyPartly,
  cloudyMostly,
}

WeatherCondition getWeatherCondition(int id, int currentTime, int sunrise, int sunset) {
  if (id >= 200 && id < 300) return WeatherCondition.thunderstorm;
  if (id >= 300 && id < 400) return WeatherCondition.drizzle;
  if (id >= 500 && id < 600) return WeatherCondition.rain;
  if (id >= 600 && id < 700) return WeatherCondition.snow;
  if (id >= 700 && id < 800) return WeatherCondition.atmosphere;
  if (id == 800) {
    bool isDay = currentTime > sunrise && currentTime < sunset;
    return isDay ? WeatherCondition.clearDay : WeatherCondition.clearNight;
  }
  if (id == 801 || id == 802) return WeatherCondition.cloudyPartly;
  return WeatherCondition.cloudyMostly;
}

List<Color> getGradientColors(WeatherCondition condition) {
  switch (condition) {
    case WeatherCondition.thunderstorm:
      return [
        const Color(0xFF1a1a2e),
        const Color(0xFF16213e),
        const Color(0xFF0f3460),
      ];
    case WeatherCondition.rain:
    case WeatherCondition.drizzle:
      return [
        const Color(0xFF1e3a5f),
        const Color(0xFF2d6a9f),
        const Color(0xFF4a9eca),
      ];
    case WeatherCondition.snow:
      return [
        const Color(0xFFbdcfe8),
        const Color(0xFFdbe9f5),
        const Color(0xFFf0f7ff),
      ];
    case WeatherCondition.atmosphere:
      return [
        const Color(0xFF5c6b7c),
        const Color(0xFF8599aa),
        const Color(0xFFa8bcc9),
      ];
    case WeatherCondition.clearDay:
      return [
        const Color(0xFF1a6fc4),
        const Color(0xFF38a0e8),
        const Color(0xFF82cfff),
      ];
    case WeatherCondition.clearNight:
      return [
        const Color(0xFF0d0d2b),
        const Color(0xFF1a1a4e),
        const Color(0xFF2d2d7a),
      ];
    case WeatherCondition.cloudyPartly:
      return [
        const Color(0xFF2e7eb8),
        const Color(0xFF5ba3d0),
        const Color(0xFF8cc4e4),
      ];
    case WeatherCondition.cloudyMostly:
      return [
        const Color(0xFF4a6478),
        const Color(0xFF7a9bb0),
        const Color(0xFFa0bfd0),
      ];
  }
}