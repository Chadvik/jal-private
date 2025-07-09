class SoilData {
  static final Map<String, Map<String, dynamic>> soils = {
    "Coarse Sandy (up to 2m)": {
      "infiltrationRate": 20.0, // mm/hr
      "waterHoldingCapacity": 50.0, // mm
      "maxWaterApplication": 10.0, // mm/hr
    },
    "Light Sandy Loam (2m)": {
      "infiltrationRate": 15.0, // mm/hr
      "waterHoldingCapacity": 100.0, // mm
      "maxWaterApplication": 15.0, // mm/hr
    },
    "Clay Loam (2m)": {
      "infiltrationRate": 10.0,
      "waterHoldingCapacity": 150.0,
      "maxWaterApplication": 20.0,
    },
    // Add more soil types as needed
  };
}