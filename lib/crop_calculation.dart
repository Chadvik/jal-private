import 'dart:math';
import 'crop_data.dart';

class CropCalculator {
static Map<String, dynamic> calculateGrowthStageAndETc({
  required String crop,
  required DateTime sowDate,
  required double evapotranspiration,
  required double relativeHumidity,
  required double windSpeed,
}) {
  final cropDetails = CropData.crops[crop];
  if (cropDetails == null) {
    throw Exception("Crop data not found");
  }

  int totalDays = cropDetails['totalDays'];
  List<int> stages = List<int>.from(cropDetails['stages']);
  List<double> kcValues = List<double>.from(cropDetails['kc']);

  int daysSinceSowing = DateTime.now().difference(sowDate).inDays;

  // Handle edge cases
  if (daysSinceSowing < 0) {
    return {
      "growthStage": "Invalid",
      "kc": 0.0,
      "etc": 0.0,
      "error": "Sowing date is in the future.",
    };
  }

  if (daysSinceSowing > totalDays) {
    return {
      "growthStage": "Harvested",
      "kc": 0.0,
      "etc": 0.0,
      "message": "Crop has already been harvested.",
    };
  }

  // Determine the current growth stage and weighted Kc
  Map<String, dynamic> kcCalculation = _calculateWeightedKc(
    
    daysSinceSowing: daysSinceSowing,
    stages: stages,
    kcValues: kcValues,
  );

  double kc = kcCalculation['kc'];

  // Adjust Kc for climate conditions
  if (relativeHumidity > 80 && windSpeed < 2) {
    kc -= 0.05;
  } else if (relativeHumidity < 50 && windSpeed > 5) {
    kc += 0.05;
  }

  double etc = evapotranspiration * kc;

  return {
    "growthStage": kcCalculation['growthStage'],
    "kc": kc,
    "etc": etc,
  };
}


static Map<String, dynamic> _calculateWeightedKc({
  required int daysSinceSowing,
  required List<int> stages,
  required List<double> kcValues,
}) {
  // Calculate cumulative days for each stage
  List<int> cumulativeDays = List<int>.generate(
    stages.length,
    (index) => stages.sublist(0, index + 1).reduce((a, b) => a + b),
  );

  // Identify the current stage
  int stageIndex = -1;
  for (int i = 0; i < cumulativeDays.length; i++) {
    if (daysSinceSowing <= cumulativeDays[i]) {
      stageIndex = i;
      break;
    }
  }

  if (stageIndex == -1) {
    throw Exception("Error identifying growth stage.");
  }

  // Get details for interpolation
  int stageStartDay = (stageIndex == 0) ? 0 : cumulativeDays[stageIndex - 1];
  int daysInStage = daysSinceSowing - stageStartDay;

  double kcStart = kcValues[stageIndex];
  double kcEnd = (stageIndex < kcValues.length - 1) ? kcValues[stageIndex + 1] : kcStart;

  // Linear interpolation for Kc
  double weightedKc = kcStart +
      (kcEnd - kcStart) * (daysInStage / stages[stageIndex]);

  return {
    "growthStage": stageIndex + 1,
    "kc": weightedKc,
  };
}
}