import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({Key? key}) : super(key: key);

  @override
  _LeaderboardPageState createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  List<Map<String, dynamic>>? leaderboardData;

  @override
  void initState() {
    super.initState();
    _fetchLeaderboardData();
  }

  Future<void> _fetchLeaderboardData() async {
    try {
      // Get all reels data
      final reelsSnapshot =
      await FirebaseFirestore.instance.collection('reels').get();

      // Group reels data by userId
      final Map<String, Map<String, dynamic>> userStats = {};

      for (final doc in reelsSnapshot.docs) {
        final data = doc.data();
        final userId = data['userId'];
        final likes = data['likes'] ?? 0;
        final reportCount = data['reportCount'] ?? 0;

        if (userId != null) {
          if (!userStats.containsKey(userId)) {
            userStats[userId] = {
              'likes': 0,
              'reportCount': 0,
            };
          }
          userStats[userId]!['likes'] += likes;
          userStats[userId]!['reportCount'] += reportCount;
        }
      }

      // Fetch user details and calculate points
      final leaderboard = await Future.wait(userStats.entries.map(
            (entry) async {
          final userId = entry.key;
          final stats = entry.value;
          final likes = stats['likes'];
          final reportCount = stats['reportCount'];

          // Fetch user details from the users collection
          String userName = 'Unknown';
          try {
            final userSnapshot = await FirebaseFirestore.instance
                .collection('users')
                .doc(userId)
                .get();
            if (userSnapshot.exists) {
              final userData =
                  userSnapshot.data() as Map<String, dynamic>? ?? {};
              final firstName = userData['first_name'] ?? '';
              final lastName = userData['last_name'] ?? '';
              userName = '$firstName $lastName';
            }
          } catch (e) {
            print('Error fetching user data for userId $userId: $e');
          }

          // Calculate points: 20 points for likes and -15 points for reports
          final points = ((likes * 20) - (reportCount * 15)).toInt();

          return {
            'name': userName,
            'points': points,
          };
        },
      ));

      // Sort leaderboard by points in descending order
      leaderboard.sort((a, b) => b['points'].compareTo(a['points']));

      // Get the top 5 entries
      setState(() {
        leaderboardData = leaderboard.take(5).toList();
      });
    } catch (e) {
      // Handle any errors that may occur during data fetching
      print('Error fetching leaderboard data: $e');
      setState(() {
        leaderboardData = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        backgroundColor: Colors.blue,
      ),
      body: leaderboardData == null
          ? const Center(child: CircularProgressIndicator())
          : leaderboardData!.isEmpty
          ? const Center(child: Text('No data available'))
          : ListView.builder(
        itemCount: leaderboardData!.length,
        itemBuilder: (context, index) {
          final user = leaderboardData![index];
          final rank = index + 1;
          final name = user['name'];
          final points = user['points'];

          return ListTile(
            title: Text('$rank. $name'),
            subtitle: Text('Points: $points'),
          );
        },
      ),
    );
  }
}