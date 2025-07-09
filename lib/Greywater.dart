import 'package:flutter/material.dart';

void main() {
  runApp(GreywaterApp());
}

class GreywaterApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Greywater Recycling',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      debugShowCheckedModeBanner: false,
      home: GreywaterGuide(),
    );
  }
}

class GreywaterGuide extends StatelessWidget {
  final List<Map<String, dynamic>> steps = [
    {
      'title': 'Identify Greywater Sources',
      'details': [
        'Collect greywater from sinks, showers, and washing machines.',
        'Image: g1.png',
      ],
      'image': 'assets/g1.png',
    },
    {
      'title': 'Design the Collection System',
      'details': [
        'Install plumbing to separate greywater from blackwater.',
        'Direct greywater to a dedicated storage or treatment system.'
      ],
    },
    {
      'title': 'Primary Filtration',
      'details': [
        'Pass the collected greywater through a sand or cloth filter.',
        'Use a mesh screen at the inlet to prevent large contaminants.'
            'Image: g2.png', // Add image reference here
      ],
      'image': 'assets/g2.png',
    },
    {
      'title': 'Treatment Options',
      'details': [
        'Simple Filtration: Clean or replace filters regularly.',
        'Natural Treatment: Use a wetland system with gravel, sand, and vegetation.',
        'Biofiltration Units: Install compact treatment systems with advanced filtration.'
      ],
    },
    {
      'title': 'Storage of Treated Greywater',
      'details': [
        'Store treated water in a sealed tank with a pump for distribution.',
        'Ensure the tank prevents mosquito breeding and contamination.'
            'Image: g3.png', // Add image reference here
      ],
      'image': 'assets/g3.png',
    },
    {
      'title': 'Application of Treated Greywater',
      'details': [
        'Use treated greywater for irrigating non-edible plants and landscaping.',
        'Avoid using for drinking, cooking, or irrigating edible crops.'
      ],
    },
    {
      'title': 'Integration with Rainwater Harvesting',
      'details': [
        'Collect rooftop rainwater with gutters and pipes.',
        'Mix rainwater with treated greywater for improved irrigation safety.'
      ],
    },
    {
      'title': 'Advantages of Greywater Recycling',
      'details': [
        'Conserves water by reusing greywater for irrigation.',
        'Reduces water bills.',
        'Minimizes environmental pollution from wastewater.',
        'Improves plant health with nutrient-rich greywater.',
        'Scalable for households and communities.',
        'Eases strain on public water infrastructure.'
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Greywater Recycling Guide'),
      ),
      body: ListView.builder(
        itemCount: steps.length,
        itemBuilder: (context, index) {
          final step = steps[index];

          // Check if the image is not null and is a valid string
          String imagePath =
              step['image'] ?? ''; // Default to empty string if null

          return ExpansionTile(
            title: Text(
              step['title'] ?? 'No Title', // Add a fallback if title is null
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              // Display the image only if it's not empty
              if (imagePath.isNotEmpty) Image.asset(imagePath),
              ...(step['details'] as List<String>).map((detail) {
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