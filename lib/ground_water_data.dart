class GroundWaterData {
  final String name;
  final double annualReplenishable;
  final double naturalDischarge;
  final double netGroundWaterAvailability;
  final double irrigationDraft;
  final double domesticIndustryDraft;
  final double totalDraft;
  final double stageOfGroundWaterDevelopment;

  GroundWaterData({
    required this.name,
    required this.annualReplenishable,
    required this.naturalDischarge,
    required this.netGroundWaterAvailability,
    required this.irrigationDraft,
    required this.domesticIndustryDraft,
    required this.totalDraft,
    required this.stageOfGroundWaterDevelopment,
  });

  // Static list of ground water data for different locations
  static List<GroundWaterData> groundWaterDataList = [
    GroundWaterData(
      name: 'Magadi',
      annualReplenishable: 7810.989,
      naturalDischarge: 781.095,
      netGroundWaterAvailability: 7029.894,
      irrigationDraft: 5959.050,
      domesticIndustryDraft: 549.932,
      totalDraft: 6508.981,
      stageOfGroundWaterDevelopment: 92.590,
    ),
    GroundWaterData(
      name: 'Byadgi',
      annualReplenishable: 5030.051,
      naturalDischarge: 503.005,
      netGroundWaterAvailability: 4527.045,
      irrigationDraft: 3225.310,
      domesticIndustryDraft: 253.991,
      totalDraft: 3479.301,
      stageOfGroundWaterDevelopment: 76.856,
    ),
    GroundWaterData(
      name: 'Shiggaon',
      annualReplenishable: 6254.316,
      naturalDischarge: 384.415,
      netGroundWaterAvailability: 5869.901,
      irrigationDraft: 1642.970,
      domesticIndustryDraft: 127.648,
      totalDraft: 1770.616,
      stageOfGroundWaterDevelopment: 30.164,
    ),
    GroundWaterData(
      name: 'Hoskote',
      annualReplenishable: 6102.767,
      naturalDischarge: 610.278,
      netGroundWaterAvailability: 5492.489,
      irrigationDraft: 7511.656,
      domesticIndustryDraft: 618.000,
      totalDraft: 8129.658,
      stageOfGroundWaterDevelopment: 148.014,
    ),
    // Add other data entries as needed
  ];

  // Static method to get GroundWaterData by city name
  static GroundWaterData getByCityName(String locationName) {
    return groundWaterDataList.firstWhere(
      (data) => data.name.toLowerCase() == locationName.toLowerCase(),
      orElse: () => throw Exception('GroundWaterData for $locationName not found'),
    );
  }
}