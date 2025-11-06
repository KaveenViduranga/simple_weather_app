import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:simple_weather_app/models/weather.dart';
// No longer importing GeocodingService

class WeatherService {
  final String apiKey =
      '5a2b3a3c8d6ccef9a1c1c68abbc295de'; // Your OpenWeatherMap API key
  final String baseUrl =
      'https://api.openweathermap.org/data/2.5/weather'; // Reverting to Current Weather Data API
  // No longer using GeocodingService

  Future<Weather> getWeather(String city) async {
    final response = await http.get(
      Uri.parse('$baseUrl?q=$city&appid=$apiKey&units=metric'),
    );

    if (response.statusCode == 200) {
      final weatherJson = jsonDecode(response.body);
      return Weather.fromJson(weatherJson);
    } else if (response.statusCode == 404) {
      throw Exception('City not found');
    } else {
      throw Exception('Failed to load weather data');
    }
  }
}
