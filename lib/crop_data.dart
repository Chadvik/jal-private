class CropData {
  static final Map<String, Map<String, dynamic>> crops = {
    "Tomato": {
      "totalDays": 180,
      "stages": [35, 45, 70, 30],
      "kc": [0.45, 0.75, 1.15, 0.80],
      "rootZoneDepth": 0.6, // in meters
      "maxAllowableDepletion": 50, // in %
      "NumberOfCrops": 6,
    },
    "Cotton": {
      "totalDays": 195,
      "stages": [30, 50, 65, 50],
      "kc": [0.45, 0.75, 1.15, 0.75],
      "rootZoneDepth": 1.2,
      "maxAllowableDepletion": 60,
      "NumberOfCrops":8,
    },
    // Add other crops here
  };
}