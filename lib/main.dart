import 'package:flutter/material.dart';
import 'package:simple_weather_app/api/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:simple_weather_app/models/weather.dart';
import 'package:simple_weather_app/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: GoogleFonts.latoTextTheme(), // Use Lato from Google Fonts
        brightness: Brightness
            .dark, // Keep dark theme for now, will adjust in full UI refactor
      ),
      home: const SplashScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == '/weather') {
          return MaterialPageRoute(builder: (context) => const WeatherScreen());
        }
        return null;
      },
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _cityController = TextEditingController();
  final WeatherService _weatherService = WeatherService();
  Weather? _weatherData;
  bool _isLoading = false;
  String? _errorMessage;
  AnimationController? _animationController;
  Animation<double>? _animation;

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _loadLastCityAndGetWeather();
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController!, curve: Curves.easeInOut),
    );
    // No need to forward here, will forward on data load
  }

  Future<void> _loadLastCityAndGetWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString('last_city');
    if (lastCity != null && lastCity.isNotEmpty) {
      _cityController.text = lastCity;
      await _getWeather();
    } else {
      setState(() {
        _errorMessage = 'Please enter a city name to get weather.';
      });
    }
  }

  Future<void> _saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_city', city);
  }

  Future<void> _getWeather() async {
    if (_cityController.text.isEmpty) {
      setState(() {
        _errorMessage = 'City name cannot be empty.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _weatherData = null;
    });

    try {
      final data = await _weatherService.getWeather(_cityController.text);
      setState(() {
        _weatherData = data;
        _animationController?.reset();
        _animationController?.forward();
      });
      _saveLastCity(_cityController.text);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _animationController?.dispose();
    _cityController.dispose();
    super.dispose();
  }

  // No longer needed: _getDayOfWeek method

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Weather App',
          style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        // Removed actions for simpler UI
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color.fromARGB(255, 58, 117, 166),
              const Color.fromARGB(255, 79, 143, 164),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: <Widget>[
              TextField(
                controller: _cityController,
                decoration: InputDecoration(
                  labelText: 'Enter city name',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white70),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: _getWeather,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade400,
                  foregroundColor: Colors.deepPurple.shade900,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                ),
                child: const Text(
                  'Get Weather',
                  style: TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : _errorMessage != null
                  ? Text(
                      _errorMessage!,
                      style: GoogleFonts.lato(
                        color: Colors.redAccent,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    )
                  : _weatherData == null
                  ? Text(
                      'Enter a city to see the weather!',
                      style: GoogleFonts.lato(
                        color: Colors.white70,
                        fontSize: 18,
                      ),
                    )
                  : FadeTransition(
                      opacity: _animation!,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            _weatherData!.cityName,
                            style: GoogleFonts.poppins(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          //Image.asset(
                          // IconMapper.getWeatherIconAsset(_weatherData!.icon),
                          // width: 200,
                          // height: 200,
                          // fit: BoxFit.contain,
                          // ),
                          //Text(
                          //  '${_weatherData!.temperature.round()}°C',
                          // style: GoogleFonts.poppins(
                          //   fontSize: 80,
                          //   fontWeight: FontWeight.bold,
                          //   color: Colors.white,
                          // ),
                          // ),
                          Text(
                            _weatherData!.description.toUpperCase(),
                            style: GoogleFonts.lato(
                              fontSize: 26,
                              color: Colors.white70,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Humidity: ${_weatherData!.humidity}%',
                            style: GoogleFonts.lato(
                              fontSize: 18,
                              color: Colors.white54,
                            ),
                          ),
                          Text(
                            'Wind Speed: ${_weatherData!.windSpeed} m/s',
                            style: GoogleFonts.lato(
                              fontSize: 18,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ),
      // Removed bottom navigation bar for simpler UI
    );
  }
}
