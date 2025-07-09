import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Accessing localization strings
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations?.games ?? 'Games', // Use localized string for title
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Carousel Slider for Ads
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('banners').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      (localizations?.bannersError ?? 'Error loading banners: ${snapshot.error}') as String,
                    ),
                  );
                }

                final banners = snapshot.data?.docs ?? [];
                if (banners.isEmpty) {
                  return Center(
                    child: Text(localizations?.noBannersAvailable ?? 'No banners available at the moment.'),
                  );
                }

                return CarouselSlider(
                  options: CarouselOptions(
                    height: 200.0,
                    autoPlay: true,
                    enlargeCenterPage: true,
                  ),
                  items: banners.map((doc) {
                    final data = doc.data() as Map<String, dynamic>?;

                    return Builder(
                      builder: (BuildContext context) {
                        if (data != null &&
                            data.containsKey('imageUrl') &&
                            data.containsKey('gameRoute')) {
                          return InkWell(
                            onTap: () {
                              // Navigate to the game page when a banner is clicked
                              Navigator.pushNamed(
                                context,
                                data['gameRoute'] as String, // Cast to String
                              );
                            },
                            child: Image.network(
                              data['imageUrl'] as String,  // Cast to String
                              fit: BoxFit.cover,
                              width: MediaQuery.of(context).size.width,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.error, size: 100),
                            ),
                          );
                        } else {
                          return Text(localizations?.missingBannerData ?? 'Error: Missing banner data.');
                        }
                      },
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 20),

            // "Exciting Games" Heading
            Text(
              localizations?.excitingGames ?? 'Exciting Games', // Localized string for heading
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            // StreamBuilder for Games
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('games').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Error loading games: ${snapshot.error}'));
                }

                final games = snapshot.data?.docs ?? [];
                if (games.isEmpty) {
                  return Center(
                    child: Text(localizations?.noGamesAvailable ?? 'No games available at the moment.'),
                  );
                }

                return Column(
                  children: games.map((doc) {
                    final data = doc.data() as Map<String, dynamic>?;

                    if (data == null ||
                        !data.containsKey('title') ||
                        !data.containsKey('description') ||
                        !data.containsKey('imageUrl') ||
                        !data.containsKey('gameRoute')) {
                      return const Text('Error: Missing game data.');
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 12.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            data['gameRoute'] as String, // Cast to String
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Big Image
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(12.0),
                              ),
                              child: Image.network(
                                data['imageUrl'] as String, // Cast to String
                                height: 200,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.error, size: 200),
                              ),
                            ),
                            // Title and Description
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['title'] ?? localizations?.unknownGame ?? 'Unknown Game',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data['description'] ?? localizations?.noDescription ?? 'No description available.',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
