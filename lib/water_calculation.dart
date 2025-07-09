class WaterCalculation {
  // Calculate Gross Water Requirement
  static double calculateGrossWaterRequirement(double irrigationNeed, double irrigationEfficiency) {
    return irrigationNeed / irrigationEfficiency;
  }

  // Calculate Water Volume using gross water requirement and area
  static double calculateWaterVolume(double area, double grossWaterRequirement) {
    return grossWaterRequirement * area; // Water volume = Gross Water Requirement * Area
  }
}