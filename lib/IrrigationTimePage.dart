import 'package:flutter/material.dart';

class IrrigationTimePage extends StatefulWidget {
  final double farmArea;
  final double grossWaterRequirement;
  final String irrigationMethod;
  final double waterVolume;

  const IrrigationTimePage({
    super.key,
    required this.farmArea,
    required this.grossWaterRequirement,
    required this.irrigationMethod,
    required this.waterVolume,
  });

  @override
  State<IrrigationTimePage> createState() => _IrrigationTimePageState();
}

class _IrrigationTimePageState extends State<IrrigationTimePage> {
  double flowRate = 0.0; // Flow rate in L/min
  double irrigationTime = 0.0; // Calculated irrigation time in minutes

  void _calculateIrrigationTime() {
    if (flowRate > 0) {
      setState(() {
        irrigationTime = widget.waterVolume / flowRate +15;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Irrigation Time Calculation",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.blue[400],
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInputCard(
                  title: "Flow Rate (L/min)",
                  hintText: "Enter flow rate",
                  onChanged: (value) {
                    setState(() {
                      flowRate = double.tryParse(value) ?? 0.0;
                    });
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _calculateIrrigationTime,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[400],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "Calculate Irrigation Time",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                if (irrigationTime > 0)
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        "Estimated Irrigation Time: ${irrigationTime.toStringAsFixed(2)} minutes",
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard({
    required String title,
    required String hintText,
    required Function(String) onChanged,
  }) {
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
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: hintText,
                border: const OutlineInputBorder(),
              ),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}