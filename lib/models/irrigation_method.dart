const irrigationMethods = {
  // Northern India
  "Jammu and Kashmir": "Sprinkler Irrigation for apple orchards and saffron cultivation. Promote snowmelt water harvesting.",
  "Himachal Pradesh": "Terrace Irrigation for high-altitude farming. Focus on conserving river water.",
  "Punjab": "Drip Irrigation for wheat and rice. Emphasize canal water conservation and reduce over-extraction of groundwater.",
  "Haryana": "Micro Irrigation for mustard and cotton. Practice water-efficient cropping patterns.",
  "Uttarakhand": "Terrace Irrigation for hilly areas. Harvest rainwater effectively for off-season farming.",
  "Delhi": "Drip Irrigation for urban farming. Promote rooftop rainwater harvesting.",

  // Western India
  "Rajasthan": "Sprinkler Irrigation for arid regions. Cultivate drought-resistant crops like millet and cluster beans.",
  "Gujarat": "Drip Irrigation for cotton, groundnut, and sugarcane. Utilize canal water effectively.",
  "Maharashtra": "Drip Irrigation for sugarcane and grapes. Implement watershed development for rain-fed areas.",
  "Goa": "Surface Irrigation for paddy fields. Promote rainwater harvesting during the monsoon season.",

  // Central India
  "Madhya Pradesh": "Drip Irrigation for soybean and wheat. Recharge groundwater using farm ponds.",
  "Chhattisgarh": "Surface Irrigation for rice fields. Use check dams to conserve rainwater.",

  // Eastern India
  "Bihar": "Surface Irrigation for paddy. Utilize canal systems and promote rainwater harvesting.",
  "West Bengal": "Flood Irrigation for rice. Encourage small-scale rainwater storage structures.",
  "Jharkhand": "Check dam-based irrigation for pulses and maize. Encourage water conservation in tribal areas.",
  "Odisha": "Surface Irrigation for paddy. Emphasize water harvesting during monsoon months.",

  // Southern India
  "Andhra Pradesh": "Drip Irrigation for horticultural crops. Promote groundwater recharge.",
  "Telangana": "Drip Irrigation for cotton and maize. Conserve tank water for irrigation.",
  "Karnataka": "Drip and Sprinkler Irrigation for sugarcane and horticultural crops. Promote rainwater harvesting.",
  "Tamil Nadu": "Rainwater harvesting and drip irrigation for horticulture crops. Recharge local aquifers.",
  "Kerala": "Surface Irrigation for rice paddies. Utilize rainwater harvesting during monsoons.",

  // Northeastern India
  "Arunachal Pradesh": "Surface Irrigation for rice. Utilize natural streams for water conservation.",
  "Assam": "Flood and Surface Irrigation for rice and tea plantations. Strengthen embankments to reduce water wastage.",
  "Manipur": "Terrace Irrigation for hill farming. Promote small dam-based irrigation systems.",
  "Meghalaya": "Stream-based Irrigation for horticulture. Strengthen water conservation in tribal farming.",
  "Mizoram": "Terrace Irrigation for hill farming. Promote rainwater harvesting in community ponds.",
  "Nagaland": "Jhum cultivation with water conservation measures. Adopt check dams and terraced farming.",
  "Tripura": "Surface Irrigation for rice and rubber. Utilize tank-based irrigation systems.",
  "Sikkim": "Stream and Terrace Irrigation for cardamom and orange farming. Conserve mountain streams effectively.",

  // Union Territories
  "Andaman and Nicobar Islands": "Surface Irrigation for coconut and rice. Harvest rainwater to combat freshwater scarcity.",
  "Chandigarh": "Drip Irrigation for urban agriculture. Promote rooftop water harvesting.",
  "Dadra and Nagar Haveli and Daman and Diu": "Drip Irrigation for sugarcane and vegetables. Conserve canal water efficiently.",
  "Lakshadweep": "Promote freshwater harvesting for coconut farming. Drip Irrigation for limited farming areas.",
  "Ladakh": "Glacier melt-based irrigation for barley and vegetables. Conserve snowmelt water.",
  "Puducherry": "Drip Irrigation for horticulture. Recharge groundwater using rainwater harvesting.",

  // Other States
  "Uttar Pradesh": "Flood Irrigation for paddy and wheat. Promote sprinkler irrigation for sugarcane.",
  // "Nagaland": "Terrace and Jhum farming with water-saving techniques. Promote micro-irrigation systems."
};

String getIrrigationMethod(String state) {
  return irrigationMethods[state] ??
      "General recommendation: Adopt water-saving practices like drip or sprinkler irrigation.";
}