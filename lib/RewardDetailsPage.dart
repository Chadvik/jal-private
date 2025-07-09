import 'package:flutter/material.dart';

class RewardDetailsPage extends StatelessWidget {
  final Map<String, dynamic> reward;

  // Constructor accepting reward data
  RewardDetailsPage({required this.reward});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(reward['title'] ?? 'Reward Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reward title
            Text(
              reward['title'] ?? 'Unknown Reward',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),

            // Reward description
            Text(
              reward['description'] ?? 'No description available.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),

            // Adding a button to perform an action like claiming the reward
            ElevatedButton(
              onPressed: () {
                // Logic to claim or interact with the reward
                // This can be customized as per your requirement
                print("Reward claimed: ${reward['title']}");
              },
              child: Text('Claim Reward'),
            ),
          ],
        ),
      ),
    );
  }
}