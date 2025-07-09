import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jal/api.dart';
import 'package:jal/soil_data.dart';
import 'package:jal/weather_model.dart';
import 'package:jal/prediction_service.dart';
import 'package:jal/crop_data.dart';
import 'package:jal/crop_calculation.dart';
import 'package:jal/soilmoisture.dart';
import 'next_page.dart'; // Import NextPage for navigation

class Homepage1 extends StatefulWidget {
  const Homepage1({super.key});

  @override
  State<Homepage1> createState() => _HomePageState1();
}

class _HomePageState1 extends State<Homepage1> {
  ApiResponse? response;
  String evapotranspirationResult = "";
  String etcResult = "";
  bool inProgress = false;
  String message = "Search for the location and get recommendations";
  String selectedSoil = "Coarse Sandy (up to 2m)"; // Default soil type
  double soilMoisture = 0.0; // Soil moisture input
  String selectedCrop = "Tomato"; // Default crop type
  DateTime sowingDate = DateTime.now();
  double irrigationNeed = 0.0; // Irrigation need value
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(

          title: const Text("Water Calculation Tool",style: TextStyle(
            color: Colors.white,
          ),),
          centerTitle: true,
          backgroundColor: Colors.blue[400],
          actions: [
            IconButton(
              icon: const Icon(Icons.settings,color: Colors.white,),
              onPressed: () {
                // Add settings navigation
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchWidget(),
                const SizedBox(height: 20),
                _buildCropSelectionWidget(),
                const SizedBox(height: 20),
                if (inProgress)
                  const Center(child: CircularProgressIndicator())
                else
                  _buildWeatherAndPredictionWidget(),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      if (irrigationNeed > 0) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NextPage(irrigationNeed: irrigationNeed,selectedCrop: selectedCrop),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[400],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text("Next",
                    style: TextStyle(color: Colors.white),),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

Widget _buildSearchWidget() {
  TextEditingController searchController = TextEditingController();
  return Row(
    children: [
      Expanded(
        child: TextField(
          controller: searchController,
          decoration: InputDecoration(
            hintText: "Search location",
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.blue.shade200,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      ElevatedButton(
        onPressed: () {
          final location = searchController.text.trim();
          if (location.isNotEmpty) {
            _getWeatherAndPredictionData(location);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[400],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          "Get Data",
          style: TextStyle(color: Colors.white),
        ),
      ),
    ],
  );
}


Widget _buildCropSelectionWidget() {
  final totalDays = CropData.crops[selectedCrop]?['totalDays'] ?? 'N/A'; // Fetch total growing days

  return Card(
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Crop and Soil  Selection",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.water_damage_rounded, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: selectedCrop,
                  items: CropData.crops.keys
                      .map(
                        (crop) => DropdownMenuItem(
                          value: crop,
                          child: Text(crop),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCrop = value!;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.landscape, color: Colors.brown),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedSoil,
                    items: SoilData.soils.keys
                        .map((soil) => DropdownMenuItem(
                              value: soil,
                              child: Text(soil),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSoil = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // TextField(
            //   decoration: const InputDecoration(
            //     labelText: "Soil Moisture (%)",
            //     border: OutlineInputBorder(),
            //   ),
            //   keyboardType: TextInputType.number,
            //   onChanged: (value) {
            //     setState(() {
            //       soilMoisture = double.tryParse(value) ?? 0.0;
            //     });
            //   },
            // ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.calendar_today, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => _selectSowingDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.blue),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "Sowing Date: ${sowingDate.toLocal().toString().split(' ')[0]}",
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "Total Growing Days: $totalDays", // Display total growing days
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    ),
  );
}

  Future<void> _selectSowingDate(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: sowingDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null && pickedDate != sowingDate) {
      setState(() {
        sowingDate = pickedDate;
      });
    }
  }

Widget _buildWeatherAndPredictionWidget() {
  if (response == null) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
      ),
    );
  } else {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 30.0), // Adds space from the left
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                response?.location?.name ?? "Unknown Location",
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                response?.location?.country ?? "Unknown Country",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            
            padding: const EdgeInsets.all(16.0),
            child: Column(
              
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _dataTile("Temp", "${response?.current?.tempC ?? '--'} °C", Icons.thermostat),
                    _dataTile("Humidity", "${response?.current?.humidity ?? '--'} %", Icons.water),
                    _dataTile("Rainfall", "${response?.current?.precipMm ?? '--'} mm", Icons.cloud),
                    _dataTile("WindSpeed", "${response?.current?.windKph ?? '--'} km/h", Icons.wind_power_outlined),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  evapotranspirationResult,
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  etcResult,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}



  Widget _dataTile(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 40, color: Colors.blue[300]),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(title),
      ],
    );
  }

Future<void> _getWeatherAndPredictionData(String location) async {
  setState(() {
    inProgress = true;
  });

  try {
    response = await WeatherApi().getCurrentWeather(location);

    final predictionService = PredictionService();
    final localTime = response?.location?.localtime?.split(" ").first ?? "";
    final dateParts = localTime.split("-").map((e) => int.parse(e)).toList();
    final district = response?.location?.name ?? "";

    final predictionResult = await predictionService.getPrediction(
      district,
      dateParts[2],
      dateParts[1],
      dateParts[0],
    );

    final evapotranspiration = predictionResult['Evapotranspiration (mm)'];

    //Fetch soil moisture prediction
    
    final soilMoistureService = SoilMoistureService();
    final soilMoistureResult = await soilMoistureService.getSoilMoisture(
      district,
      dateParts[2],
      dateParts[1],
      dateParts[0],
    );

    //update soil moisture value
soilMoisture = soilMoistureResult['Soil Moisture in %'] ?? 0.0;
    

    final weather = response!.current!;
    final etcData = CropCalculator.calculateGrowthStageAndETc(
      crop: selectedCrop,
      sowDate: sowingDate,
      evapotranspiration: evapotranspiration,
      relativeHumidity: weather.humidity?.toDouble() ?? 0,
      windSpeed: weather.windKph ?? 0,
    );

    // Add error handling
    if (etcData.containsKey('error')) {
      setState(() {
        etcResult = "Error: ${etcData['error']}";
        irrigationNeed = 0.0;
      });
      return;
    }

    if (etcData['growthStage'] == "Harvested") {
      setState(() {
        etcResult = "${etcData['message']}";
        irrigationNeed = 0.0;
      });
      return;
    }

    final soilDetails = SoilData.soils[selectedSoil];
    final waterHoldingCapacity = soilDetails?['waterHoldingCapacity'] ?? 0.0;
    final rootZoneDepth = CropData.crops[selectedCrop]?['rootDepth'] ?? 0.0;
    final maxAllowableDepletion = (CropData.crops[selectedCrop]?['maxAllowableDepletion'] ?? 0) / 100;

    final precipitation = weather.precipMm ?? 0.0;
    double pe = precipitation > 75
        ? (0.8 * precipitation - 25) / 30
        : (0.6 * precipitation - 10) / 30;
    if (pe < 0) pe = 0;

    double etc = etcData['etc'] ?? 0.0;
    double depletion = maxAllowableDepletion * waterHoldingCapacity * rootZoneDepth;
    double calculatedIrrigationNeed = (soilMoisture/100 < depletion)
        ? etc - soilMoisture/100
        : etc - (soilMoisture/100 - depletion);

    setState(() {
      evapotranspirationResult =
      // "Soil Moisture API Response: $soilMoistureResult";
          // "soilMoisture:${soilMoisture.toStringAsFixed(2)}%" ;
          "Evapotranspiration: ${evapotranspiration.toStringAsFixed(2)} mm/day";
      etcResult = "ETc: ${etc.toStringAsFixed(2)} mm/day\n"
          "Effective Rainfall (Pe): ${pe.toStringAsFixed(2)} mm/day\n"
          "Irrigation Need (IN): ${calculatedIrrigationNeed.toStringAsFixed(2)} mm/day";
      irrigationNeed = calculatedIrrigationNeed;  // Update the class field
    });
  } catch (e) {
    setState(() {
      message = "Failed to get data";
      response = null;
      evapotranspirationResult = "";
      etcResult = "";
      irrigationNeed = 0.0;
    });
  } finally {
    setState(() {
      inProgress = false;
    });
  }
  }
}