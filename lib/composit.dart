import 'package:flutter/material.dart';

void main() {
  runApp(CompostApp());
}

class CompostApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Composting Wastewater',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: CompostGuide(),
    );
  }
}

class CompostGuide extends StatelessWidget {
  final List<Map<String, dynamic>> steps = [
    {
      'title': 'Identify Wastewater Sources',
      'details': [
        'Use wastewater from non-toxic household sources, such as water from washing dishes, rinsing vegetables, or from sinks (excluding highly contaminated water such as from toilets or washing machines with detergents).',
        'Avoid using wastewater with high chemical content (e.g., bleach, pesticides) as it can harm the composting process.',
      ],
    },
    {
      'title': 'Prepare the Composting Bin',
      'details': [
        'Choose a compost bin or designated area for mixing organic kitchen scraps and wastewater.',
        'Ensure the bin has proper drainage and airflow to support aerobic decomposition. A well-ventilated compost bin helps prevent odor and anaerobic conditions.',
      ],
      'image': 'assets/c1.png', // Image reference
    },
    {
      'title': 'Add Organic Kitchen Scraps',
      'details': [
        'Collect kitchen waste such as fruit and vegetable scraps, coffee grounds, eggshells, and other biodegradable materials.',
        'Chop or shred larger items to speed up decomposition.',
      ],
    },
    {
      'title': 'Mix Wastewater with Organic Scraps',
      'details': [
        'Gradually add wastewater to the compost bin along with the kitchen scraps.',
        'The wastewater will mix with the organic matter, providing moisture to aid decomposition while also enriching the compost.',
        'Maintain a balance of carbon (dry leaves, paper) and nitrogen (wet organic matter) in the compost for efficient decomposition.',
      ],
    },
    {
      'title': 'Monitor and Turn the Pile',
      'details': [
        'Turn the compost regularly (every 2-3 weeks) to promote aeration and mix the contents. This ensures that organic matter decomposes evenly.',
        'Ensure the compost stays moist but not too wet; adjust with more kitchen scraps or dry materials if it becomes soggy.',
      ],
      'image': 'assets/c2.png', // Image reference
    },
    {
      'title': 'Compost Tea Production',
      'details': [
        'Over time, as the organic matter breaks down, the wastewater will leach through the compost, resulting in compost tea (a nutrient-rich liquid).',
        'Collect the compost tea by placing a container at the bottom of the bin or under the compost pile where excess water can drain.',
      ],
    },
    {
      'title': 'Final Compost and Application',
      'details': [
        'After several months of composting, the organic matter should break down into dark, crumbly compost. This is ready to be used in your garden.',
        'Apply the final compost to garden beds or use compost tea as a natural fertilizer for plants and soil enrichment.',
        'Compost tea can be diluted and used for watering potted plants or garden plants, providing both nutrients and moisture.',
      ],
      'image': 'assets/c3.png', // Image reference
    },
    {
      'title': 'Advantages of Composting Wastewater',
      'details': [
        'Soil Enrichment: The compost produced is rich in nutrients that improve soil fertility, structure, and moisture retention, making it ideal for garden beds and potted plants.',
        'Waste Reduction: Reduces the amount of organic waste sent to landfills while also treating wastewater in an eco-friendly manner.',
        'Water Conservation: The compost retains moisture and gradually releases it into the soil, reducing the need for frequent watering of plants.',
        'Nutrient-Rich Fertilizer: Compost tea is a natural liquid fertilizer that provides plants with essential nutrients, enhancing their growth and health.',
        'Sustainable Water Treatment: Using wastewater in composting provides a simple, low-cost way to treat household water without relying on energy-intensive treatment methods.',
        'Improved Plant Health: Compost tea contains beneficial microorganisms that help in maintaining healthy soil and promoting strong, healthy plants.',
        'Cost-Effective: Eliminates the need to buy chemical fertilizers, offering a natural and free alternative.',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Composting Wastewater Guide'),
      ),
      body: ListView.builder(
        itemCount: steps.length,
        itemBuilder: (context, index) {
          final step = steps[index];

          // Ensure image is not null
          String imagePath = step['image'] ?? '';

          return ExpansionTile(
            title: Text(
              step['title'] ?? 'No Title', // Fallback if title is null
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              // Display the image only if it's not empty
              if (imagePath.isNotEmpty) Image.asset(imagePath),
              ... (step['details'] as List<String>).map((detail) {
                return ListTile(
                  title: Text(detail),
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }
}