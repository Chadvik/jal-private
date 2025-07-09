import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:jal/models/weather_model.dart';
import 'package:jal/services/weather_service.dart';
import 'package:jal/services/suggestion_service.dart';
import 'package:intl/intl.dart';


class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _weatherService = WeatherService('dd07f1eb64c9e46d26ef19e2c70028cf'); // Replace with your OpenWeatherMap API key
  final _suggestionService = SuggestionService();
  Weather? _weather;
  String? _suggestion;

  _fetchWeatherAndSuggestion() async {
    try {
      // Fetch current city based on geolocation
      String cityName = await _weatherService.getCurrentCity();
      // String cityName= "Jaipur";
      // String cityName= "Indore";

      // Fetch weather data
      final weather = await _weatherService.getWeather(cityName);
      

      // Detect state based on city (Replace with proper logic/API)
      String state = _getStateFromCity(cityName);


      // Generate suggestion based on weather and location
      String suggestion = _suggestionService.generateSuggestion(
        weather.cityName,
        state,
        weather.temperature,
        50, // Placeholder for humidity, can be replaced with actual data if available
        weather.mainCondition,
      );

      setState(() {
        _weather = weather;
        _suggestion = suggestion;
      });
    } catch (e) {
      print(e);
    }
  }

  String _getStateFromCity(String city) {
    // Mock mapping of cities to states
    Map<String, String> cityStateMap = {
  // Northern India
    "Srinagar": "Jammu and Kashmir",
    "Shimla": "Himachal Pradesh",
    "Amritsar": "Punjab",
    "Chandigarh": "Punjab", // Shared capital of Punjab and Haryana
    "Gurgaon": "Haryana",
    "Dehradun": "Uttarakhand",
    "Delhi": "Delhi",

    // Western India
    "Jaipur": "Rajasthan",
    "Jodhpur": "Rajasthan",
    "Ahmedabad": "Gujarat",
    "Surat": "Gujarat",
    "Mumbai": "Maharashtra",
    "Pune": "Maharashtra",
    "Panaji": "Goa",

    // Central India
    "Bhopal": "Madhya Pradesh",
    "Indore": "Madhya Pradesh",
    "Raipur": "Chhattisgarh",
    "Bilaspur": "Chhattisgarh",

    // Eastern India
    "Patna": "Bihar",
    "Gaya": "Bihar",
    "Kolkata": "West Bengal",
    "Durgapur": "West Bengal",
    "Ranchi": "Jharkhand",
    "Jamshedpur": "Jharkhand",
    "Bhubaneswar": "Odisha",
    "Cuttack": "Odisha",

    // Southern India
    "Hyderabad": "Telangana",
    "Warangal": "Telangana",
    "Vishakhapatnam": "Andhra Pradesh",
    "Amaravati": "Andhra Pradesh",
    "Chennai": "Tamil Nadu",
    "Madurai": "Tamil Nadu",
    "Bengaluru": "Karnataka",
    "Mysore": "Karnataka",
    "Thiruvananthapuram": "Kerala",
    "Kochi": "Kerala",

    // Northeastern India
    "Itanagar": "Arunachal Pradesh",
    "Guwahati": "Assam",
    "Shillong": "Meghalaya",
    "Imphal": "Manipur",
    "Aizawl": "Mizoram",
    "Kohima": "Nagaland",
    "Agartala": "Tripura",
    "Gangtok": "Sikkim",

    // Union Territories
    "Port Blair": "Andaman and Nicobar Islands",
    "Daman": "Dadra and Nagar Haveli and Daman and Diu",
    "Silvassa": "Dadra and Nagar Haveli and Daman and Diu",
    "Leh": "Ladakh",
    "Kargil": "Ladakh",
    "Puducherry": "Puducherry",
    "Kavaratti": "Lakshadweep",
  };
    return cityStateMap[city] ?? "Unknown State";
  }

  String getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) return 'assets/no.json'; // Default to no data

    switch (mainCondition.toLowerCase()) {
      case 'dust':
      case 'fog':
      case 'mist':
      case 'smoke':
        return 'assets/fog.json';
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'assets/rain.json';
      case 'clouds':
        return 'assets/cloud.json';
      case 'thunderstorm':
        return 'assets/thunderMan.json';
      case 'clear':
        return 'assets/sunny.json';
      case 'haze':
        return 'assets/haze.json';
      default:
        return 'assets/sunny_man.json';
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchWeatherAndSuggestion();
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('EEE, MMM d, yyyy').format(DateTime.now());

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF89CFF0), Color(0xFF2B65EC)], // Gradient for background
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // City Name
                Text(
                  _weather?.cityName ?? "Fetching location...",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Weather Animation
                if (_weather != null)
                  Lottie.asset(
                    getWeatherAnimation(_weather?.mainCondition),
                    height: 150,
                    width: 150,
                    fit: BoxFit.cover,
                  )
                else
                  const CircularProgressIndicator(
                    color: Colors.white,
                  ),
                const SizedBox(height: 20),

                // Temperature Display
                Text(
                  _weather != null
                      ? '${_weather!.temperature.round()}°C'
                      : 'Loading...',
                  style: const TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),

                // Weather Condition
                Text(
                  _weather?.mainCondition ?? 'Waiting...',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),

                // Date Display
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 40),

                // Suggestion Display
                if (_suggestion != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      _suggestion!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  const Text(
                    "Fetching suggestions...",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 40),

                // Refresh Button
                GestureDetector(
                  onTap: _fetchWeatherAndSuggestion,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.refresh,
                          color: Color(0xFF2B65EC),
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Refresh",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2B65EC),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}