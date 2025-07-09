// suggestion_service.dart
import 'package:jal/models/irrigation_method.dart';

class SuggestionService {
  String generateSuggestion(String city, String state, double temperature, double humidity, String condition) {
    String irrigationMethod = getIrrigationMethod(state);

    String weatherTip = "";
    if (condition.toLowerCase().contains("rain")) {
      weatherTip = "Rain is expected. Plan for rainwater harvesting.";
    } else if (temperature > 35) {
      weatherTip = "High temperatures detected. Minimize evaporation with drip irrigation.";
    } else if (humidity < 30) {
      weatherTip = "Low humidity detected. Avoid over-irrigation.";
    } else {
      weatherTip = "Weather conditions are normal.";
    }

    return "Irrigation Approach: $irrigationMethod Weather Condition: $weatherTip";
  }
}