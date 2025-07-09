import 'package:flutter/material.dart';

class FAQPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Frequently Asked Questions'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildFAQItem(
              context,
              'How can I access rewards?',
              'You can access rewards by posting reels on our platform. Your engagement (likes and reports) on each post will determine your reward eligibility. The more engagement your posts receive, the higher your chances of unlocking rewards.',
            ),
            _buildFAQItem(
              context,
              'How are rewards calculated?',
              'Rewards are calculated based on the number of likes and reports on your posts (reels). A post with more likes and positive reports will earn more points, which can be redeemed for rewards.',
            ),
            _buildFAQItem(
              context,
              'What are the advantages of getting rewards?',
              'By claiming our rewards, you gain access to exclusive offers, discounts, and other benefits. Additionally, claiming rewards increases your credibility on the platform and gives you an edge in the community.',
            ),
            _buildFAQItem(
              context,
              'What rewards can I get?',
              'Our rewards include gift cards, exclusive discounts, and other exciting offers. You can view all available rewards in the rewards section of our app.',
            ),
            _buildFAQItem(
              context,
              'How do rewards help me stand out?',
              'Claiming rewards and applying through our given link gives you a prioritized status, allowing you to gain more offers and opportunities. As a reward holder, you will be given more visibility and will have an edge over others in the community.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(BuildContext context, String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            answer,
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}