// irrigation_method_data.dart
class IrrigationMethodData {
  static const Map<String, double> irrigationMethods = {
    'Flood Irrigation': 0.60, // Average of 50-70%
    'Drip Irrigation': 0.875, // Average of 80-95%
    'Sprinkler Irrigation': 0.80, // Average of 70-90%
    'Subsurface Drip Irrigation (SDI)': 0.925, // Average of 90-95%
    'Center Pivot Irrigation': 0.80, // Average of 75-85%
    'Basin Irrigation': 0.70, // Average of 60-80%
    'Furrow Irrigation': 0.70, // Average of 60-80%
    'Manual Irrigation': 0.45, // Efficiency <50%
  };
}