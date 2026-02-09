import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:new_project/models/weather_model.dart';

class WeatherService {
  final String apiKey;
  final String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  WeatherService({required this.apiKey});

  Future <Weather> fetchWeather(String city) async {
    try {
      final url = Uri.parse(
        '$baseUrl?q=${Uri.encodeComponent(city)}&appid=$apiKey&units=metric',
      );
      final resp = await http.get(url);

      if (resp.statusCode == 200) {
        final jsonData = json.decode(resp.body);
        return Weather.fromJson(jsonData);
      } else (
        throw Exception('Failed to load weather data')
      );
    }catch (e) {
      rethrow;
    }
  }
}