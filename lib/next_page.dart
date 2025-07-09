import 'package:flutter/material.dart';
import 'water_calculation.dart'; // Import water calculation methods
import 'irrigation_method_data.dart'; // Import irrigation method data
import 'homepage1.dart';
import 'package:jal/IrrigationTimePage.dart';
import 'package:jal/crop_data.dart';

class NextPage extends StatefulWidget {
  final double irrigationNeed;
  final String selectedCrop;

  const NextPage({
    super.key,
    required this.irrigationNeed,
    required this.selectedCrop,
  });



  @override
  State<NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<NextPage> {
  String selectedCrop = "";
  String selectedIrrigationMethod = 'Flood Irrigation'; // Default
  double irrigationEfficiency = 0.60; // Default efficiency for Flood Irrigation
  double farmArea = 0.0; // Farm area in square meters
  double waterVolume = 0.0;
  double grossWaterRequirement = 0.0;
  
   @override
  void initState() {
    super.initState();
    selectedCrop = widget.selectedCrop; // Update the selected crop
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Irrigation Calculations",style: TextStyle(
            color: Colors.white
          ),),
          centerTitle: true,
          backgroundColor: Colors.blue[400],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIrrigationMethodWidget(),
                const SizedBox(height: 20),
                _someAssumptions1(),
                const SizedBox(height:20),
                _buildFarmAreaInput(),
                const SizedBox(height: 20),
                if (farmArea > 0) _buildCalculatedResults(),
                const SizedBox(height: 20),
                // Center(
                //   child: ElevatedButton(
                //     onPressed: () {
                //       Navigator.pop(context); // Navigate back to the previous screen
                //     },
                //     style: ElevatedButton.styleFrom(
                //       backgroundColor: Colors.blue[400],
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(20),
                //       ),
                //     ),
                //     child: const Text("Back",style: TextStyle(color: Colors.white),),
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIrrigationMethodWidget() {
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
              "Select Irrigation Method ",
              
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.opacity, color: Colors.blue),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedIrrigationMethod,
                    items: IrrigationMethodData.irrigationMethods.keys
                        .map(
                          (method) => DropdownMenuItem(
                            value: method,
                            child: Text(method),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedIrrigationMethod = value!;
                        irrigationEfficiency = IrrigationMethodData
                            .irrigationMethods[selectedIrrigationMethod]!;
                        _calculateWaterValues();
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _someAssumptions1() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child:  Padding(
        padding:  const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             const Text(
              "Assumptions:-",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text
            ("If we have a farming area of 1 m² for ${this.selectedCrop}",
            style: const  TextStyle(fontSize: 17),
            ),
            Text(
            "Assuming the number of ${this.selectedCrop} crops sown in 1 m² area is  ${CropData.crops[selectedCrop]?['NumberOfCrops'] ?? 'Unknown'}",
            style: const TextStyle(fontSize: 17),
          ),

          ],
        ),
      ),
    );
  }

  Widget _buildFarmAreaInput() {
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
              "Enter Farm Area",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: "Farm Area in m²",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                if (value.isNotEmpty) {
                  setState(() {
                    farmArea = double.tryParse(value) ?? 0.0;
                    _calculateWaterValues();
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatedResults() {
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
            "Calculation Results",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            "Gross Water Requirement: ${grossWaterRequirement.toStringAsFixed(2)} L",
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 10),
          const Text(
            "This is the water requirement per crop situated in an area of 1 m²",
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 10),
          Text(
            "Water Volume: ${(waterVolume * (CropData.crops[selectedCrop]?['NumberOfCrops'] ?? 1)).toStringAsFixed(2)} L",
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(
              onPressed: () {
                // Navigate to IrrigationTimePage
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => IrrigationTimePage(
                      farmArea: farmArea,
                      grossWaterRequirement: grossWaterRequirement,
                      irrigationMethod: selectedIrrigationMethod,
                      waterVolume: waterVolume,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[400],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                "Next",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  void _calculateWaterValues() {
    if (farmArea > 0 && widget.irrigationNeed > 0) {
      grossWaterRequirement = WaterCalculation.calculateGrossWaterRequirement(
        widget.irrigationNeed,
        irrigationEfficiency,
      );
      waterVolume = WaterCalculation.calculateWaterVolume(
        farmArea,
        grossWaterRequirement,
      );
    }
  }
}