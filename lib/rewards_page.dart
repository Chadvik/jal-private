import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:jal/RewardDetailsPage.dart'; // Import for Firebase Authentication
import 'package:jal/faq_page.dart'; // Import for FAQ page

class RewardsPage extends StatefulWidget {
  @override
  _RewardsPageState createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  List<Map<String, dynamic>> leaderboardData = [];
  Map<String, dynamic> currentUser = {}; // Store current user's data

  @override
  void initState() {
    super.initState();
    _fetchLeaderboardData();
  }

  Future<void> _fetchLeaderboardData() async {
    try {
      final reelsSnapshot =
          await FirebaseFirestore.instance.collection('reels').get();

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

      final leaderboard = await Future.wait(userStats.entries.map(
        (entry) async {
          final userId = entry.key;
          final stats = entry.value;
          final likes = stats['likes'];
          final reportCount = stats['reportCount'];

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

          final points = ((likes * 20) - (reportCount * 15)).toInt();

          return {
            'userId': userId,
            'name': userName,
            'points': points,
          };
        },
      ));

      leaderboard.sort((a, b) => b['points'].compareTo(a['points']));

      setState(() {
        leaderboardData = leaderboard;
      });

      _fetchCurrentUser();
    } catch (e) {
      print('Error fetching leaderboard data: $e');
      setState(() {
        leaderboardData = [];
      });
    }
  }

  Future<void> _fetchCurrentUser() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;

      if (userId != null) {
        // Query the leaderboard collection to get the current user's data
        final currentUserSnapshot = await FirebaseFirestore.instance
            .collection('leaderboard')
            .where('userId', isEqualTo: userId)
            .limit(1)
            .get();

        if (currentUserSnapshot.docs.isNotEmpty) {
          setState(() {
            currentUser = currentUserSnapshot.docs.first.data();
          });
        } else {
          // Handle case where user is not found in the leaderboard
          setState(() {
            currentUser = {'userId': userId, 'points': 0};
          });
        }
      }
    } catch (e) {
      print('Error fetching current user data: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchRewards() async {
    final rewardsSnapshot =
        await FirebaseFirestore.instance.collection('rewards').get();

    return rewardsSnapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<void> claimReward(
      Map<String, dynamic> reward, Map<String, dynamic> currentUser) async {
    final userId = currentUser['userId'];
    final userPoints = currentUser['points'] ?? 0;
    final pointsRequired = reward['pointsRequired'] ?? 0;

    if (userPoints >= pointsRequired) {
      try {
        final db = FirebaseFirestore.instance;

        // Deduct points from the user's total points, ensuring it doesn't go below 0
        final updatedPoints =
            (userPoints - pointsRequired).clamp(0, double.infinity).toInt();

        // Update the user's points in the users collection
        await db.collection('users').doc(userId).update({
          'points': updatedPoints,
        });

        // Add the claimed reward to the user's claimed rewards collection
        await db
            .collection('users')
            .doc(userId)
            .collection('claimedRewards')
            .add({
          'title': reward['title'],
          'link': reward['link'],
          'claimedAt': Timestamp.now(),
        });

        // Update the leaderboard collection with the new points
        final leaderboardSnapshot = await db
            .collection('leaderboard')
            .where('userId', isEqualTo: userId)
            .limit(1)
            .get();

        if (leaderboardSnapshot.docs.isNotEmpty) {
          final leaderboardDoc = leaderboardSnapshot.docs.first;
          await db.collection('leaderboard').doc(leaderboardDoc.id).update({
            'points': updatedPoints,
          });
        }

        // Optionally, update the pointsRequired in the rewards collection
        final rewardDocId = reward[
            'id']; // Assuming you have an 'id' field in rewards collection

        if (rewardDocId != null) {
          await db.collection('rewards').doc(rewardDocId).update({
            'pointsRequired': 0,
          });
        }

        // Update the current user's points locally
        setState(() {
          currentUser['points'] = updatedPoints;
        });

        // Show a success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${reward['title']} claimed successfully!')),
        );
      } catch (e) {
        print('Error claiming reward: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to claim reward. Try again later.')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Not enough points to claim this reward.')),
      );
    }
  }

  Widget _buildCurrentPoints(Map<String, dynamic> currentUser) {
    final currentPoints = currentUser['points'] ?? 0;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Your Current Points:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            '$currentPoints',
            style: const TextStyle(fontSize: 18, color: Colors.blue),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Rewards'),
          backgroundColor: Colors.blue,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rewards'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          _buildCurrentPoints(currentUser),
          Expanded(
            child: FutureBuilder(
              future: fetchRewards(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final rewards = snapshot.data as List<Map<String, dynamic>>;
                return ListView.builder(
                  itemCount: rewards.length + 1, // Add 1 for the FAQs card
                  itemBuilder: (context, index) {
                    if (index == rewards.length) {
                      return Card(
                        child: ListTile(
                          title: Text('FAQs'),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    FAQPage(), // Navigate to FAQPage
                              ),
                            );
                          },
                        ),
                      );
                    }

                    final reward = rewards[index];

                    final isClaimable = currentUser['points'] >=
                        (reward['pointsRequired'] ?? 0);

                    return Card(
                      child: ListTile(
                        title: Text(reward['title'] ?? 'Unknown Reward'),
                        subtitle: Text(
                          reward['description'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: ElevatedButton(
                          onPressed: isClaimable
                              ? () => claimReward(reward, currentUser)
                              : null,
                          child: Text(
                            '${reward['pointsRequired'] ?? 0} Points',
                          ),
                        ),
                        onTap: () {
                          // Navigate to the details page
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RewardDetailsPage(reward: reward),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}