import 'package:flutter/material.dart';
import 'crop_journey_dashboard.dart';

class CropSelectionPage extends StatelessWidget {
  final List<String> crops;

  const CropSelectionPage({required this.crops});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select a Crop',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0xFF1E90FF), // Use Dodger Blue
      ),
      body: ListView.builder(
        itemCount: crops.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              title: Text(crops[index]),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CropJourneyDashboard(cropName: crops[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}