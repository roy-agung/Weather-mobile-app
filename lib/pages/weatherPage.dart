import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:new_project/service/weather_service.dart';
import 'package:new_project/widget/card_widget.dart';
import 'package:new_project/models/weather_model.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  Weather? _weather;
  bool _isloading = false;

  Future<void> _getWeather(String city) async {
    setState(() => _isloading = true);
    try {
      final service = WeatherService(
        apiKey: "a645d48c236efc6010ecdd3a23503c75",
      );
      final weather = await service.fetchWeather(city);
      setState(() => _weather = weather);
    } catch (e) {
      setState(() {
        _weather = null;
      });
    } finally {
      setState(() {
        _isloading = false;
      });
    }
  }

  String getWeatherAnimation() {
    final main = _weather?.mainCondition.toLowerCase();
    switch (main) {
      case 'rain':
        return "assets/icons/rainy.json";
      case 'snow':
        return "assets/icons/snowy.json";
      case 'haze':
        return "assets/icons/foggy.json";
      case 'clear':
        return "assets/icons/sunny.json";
      case 'clouds':
        return "assets/icons/cloudy.json";
      case 'thunderstorm':
        return "assets/icons/thunder.json";
      default:
        return "assets/icons/sunny.json";
    }
  }

  LinearGradient getBackgroundGradient() {
    final condition = _weather?.mainCondition.toLowerCase() ?? "";

    switch (condition) {
      case "clear":
        return const LinearGradient(
          colors: [Color(0xFF6dd5ed), Color(0xFF2193b0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case "clouds":
        return LinearGradient(
          colors: [Colors.blueGrey.shade100, Colors.blueGrey.shade300],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case "rain":
        return LinearGradient(
          colors: [Colors.blueGrey, Colors.indigo.shade800],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case "thunderstorm":
        return const LinearGradient(
          colors: [Color(0xFF4286f4), Color(0xFF373B44)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case "snow":
        return const LinearGradient(
          colors: [Colors.white, Colors.blueAccent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case "mist":
      case "fog":
      case "haze":
        return LinearGradient(
          colors: [Colors.grey.shade400, Colors.grey.shade200],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      default:
        return const LinearGradient(
          colors: [Colors.grey, Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(gradient: getBackgroundGradient()),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 25),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    //Search bar
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      //search bar
                      child: TextField(
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.search, color: Colors.white),
                          hintText: 'Input Location...',
                          hintStyle: GoogleFonts.poppins(
                            color: Colors.white,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 15),
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                        onSubmitted: (value) {
                          if (value.isNotEmpty) {
                            _getWeather(value);
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 50),
                    //Nama Kota
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isloading
                          ? const LinearProgressIndicator()
                          : Text(
                              _weather?.cityName ?? "Search for a location",
                              key: ValueKey(_weather?.cityName ?? "empty"),
                              style: GoogleFonts.poppins(
                                fontSize: 30,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                    SizedBox(height: 20),
                    //Animasi cuaca
                    Column(
                      children: [
                        SizedBox(
                          height: 220,
                          width: 220,
                          child: Lottie.asset(
                            getWeatherAnimation(),
                            fit: BoxFit.contain,
                          ),
                        ),
                        SizedBox(height: 15),
                        Text(
                          "${_weather?.temperature.round() ?? "--"}°",
                          style: GoogleFonts.poppins(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "${_weather?.mainCondition ?? "--"}",
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        SizedBox(height: 25),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InfoCard(
                              icon: Icons.water_drop,
                              iconColor: Colors.blue,
                              value: _weather != null
                                  ? "${_weather?.humidity}%"
                                  : "--",
                              label: "Humidity",
                              valueSize: 16,
                              labelSize: 16,
                            ),
                            InfoCard(
                              icon: Icons.air,
                              iconColor: Colors.green,
                              value: _weather != null
                                  ? "${_weather?.windSpeed} km/h"
                                  : "--",
                              label: "Wind",
                              valueSize: 16,
                              labelSize: 16,
                            ),
                            InfoCard(
                              icon: Icons.thermostat,
                              iconColor: Colors.red,
                              value: _weather != null
                                  ? "${_weather?.feelsLike}°"
                                  : "--",
                              label: "Feels like",
                              valueSize: 16,
                              labelSize: 16,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
