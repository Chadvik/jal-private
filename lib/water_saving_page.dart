import 'package:flutter/material.dart';

class WaterSavingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Water Saving Tips'),
        backgroundColor: Colors.blue, // AppBar color
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Heading
            Text(
              'Water Saving Tips',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent, // Heading color
              ),
            ),
            SizedBox(height: 20),

            // Image below the heading
            Center(
              child: Image.network(
                'https://drive.google.com/uc?export=view&id=1ozdBb4Q9rq8DplMXKrlDS7z-pV9SuaBL',
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Text(
                    'Image not available',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  );
                },
              ),
            ),
            SizedBox(height: 20),

            // Water Conservation Section
            _buildSectionTitle('Water Conservation'),
            _buildSectionContent(
              '1. Turn off the tap while brushing your teeth or washing dishes.\n'
              '2. Use a broom instead of hosing down driveways and sidewalks.\n'
              '3. Fix leaks promptly to prevent water wastage.\n'
              '4. Use water-efficient appliances like washing machines and dishwashers.',
            ),
            SizedBox(height: 20),

            // Water Reuse Section
            _buildSectionTitle('Water Reuse'),
            _buildSectionContent(
              '1. Reuse water from washing vegetables or fruits for watering plants.\n'
              '2. Collect greywater from baths and showers for landscape irrigation.\n'
              '3. Install a rainwater harvesting system to collect and reuse rainwater.',
            ),
            SizedBox(height: 20),

            // Rainwater Harvesting Section
            _buildSectionTitle('Rainwater Harvesting'),
            _buildSectionContent(
              '1. Install a rainwater harvesting system with a collection tank for storage.\n'
              '2. Use the collected water for irrigation, flushing toilets, or cleaning purposes.\n'
              '3. Ensure the system is properly maintained to prevent contamination.',
            ),
            SizedBox(height: 20),

            // Call to action
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: ElevatedButton(
                onPressed: () {
                  // Action when button is pressed (e.g., navigate to another page)
                },
                child: Text('Learn More'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
                  textStyle: TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget for Section Title
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.blue,
      ),
    );
  }

  // Widget for Section Content
  Widget _buildSectionContent(String content) {
    return Text(
      content,
      style: TextStyle(
        fontSize: 15,
        color: Colors.black87,
      ),
    );
  }
}