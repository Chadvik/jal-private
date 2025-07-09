import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyFarmGame());
}

class MyFarmGame extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: FarmGameScreen(),
    );
  }
}

class FarmGameScreen extends StatefulWidget {
  @override
  _FarmGameScreenState createState() => _FarmGameScreenState();
}

class _FarmGameScreenState extends State<FarmGameScreen> {
  double characterX = 0.0;
  double characterY = 0.0;
  List<Map<String, dynamic>> crops = []; // List to store multiple crops
  int score = 0; // Score variable

  String? characterSpriteUrl;
  String? soilSpriteUrl;
  String? growingSpriteUrl;
  String? wateringSpriteUrl;
  String? fullyGrownSpriteUrl;
  String? backgroundImageUrl;
  String? harvestedSpriteUrl;

  @override
  void initState() {
    super.initState();
    loadSprites();
  }

  Future<void> loadSprites() async {
    try {
      final spriteData =
      await FirebaseFirestore.instance.collection('sprites').get();
      setState(() {
        characterSpriteUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'character')['imageURL'];
        soilSpriteUrl =
        spriteData.docs.firstWhere((doc) => doc.id == 'soil')['imageURL'];
        growingSpriteUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'growing')['imageURL'];
        wateringSpriteUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'watering')['imageURL'];
        fullyGrownSpriteUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'fullyGrown')['imageURL'];
        harvestedSpriteUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'harvested')['imageURL'];
        backgroundImageUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'background')['imageURL'];
      });
    } catch (e) {
      print("Error loading sprites: $e");
    }
  }

  void moveCharacter(String direction) {
    setState(() {
      if (direction == 'up') {
        if (characterY > 0) characterY -= 0.1;
      }
      if (direction == 'down') {
        if (characterY < 1) characterY += 0.1;
      }
      if (direction == 'left') {
        if (characterX > 0) characterX -= 0.1;
      }
      if (direction == 'right') {
        if (characterX < 1) characterX += 0.1;
      }
    });
  }

  void placeCrop(double x, double y) {
    setState(() {
      crops.add({
        'x': x,
        'y': y,
        'stage': 1, // Initial stage is soil
        'waterCount': 0, // Track how many times the crop has been watered
      });
    });
  }

  void progressCropStage(int index) {
    // Check if the crop is already dead
    if (crops[index]['stage'] == 6) {
      return; // Do nothing if the crop is already dead
    }

    // Check if the crop is in the "harvested" stage and is being watered
    if (crops[index]['stage'] == 5) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Water Overuse Warning"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("You are wasting water! Your crop has died."),
                SizedBox(height: 10),
                Text(
                  '❌',
                  style: TextStyle(
                    fontSize: 40, // Adjust the size as needed
                    color: Colors.red, // Optional: color for emphasis
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    // Change the crop stage to "dead" (6)
                    crops[index]['stage'] = 6; // Dead state
                    score -= 20; // Deduct points for overwatering
                  });
                },
                child: Text("OK"),
              ),
            ],
          );
        },
      );
      return; // Exit function to prevent further state change
    }

    // Update the water count for the crop
    setState(() {
      if (crops[index]['waterCount'] == null) {
        crops[index]['waterCount'] = 1;
      } else {
        crops[index]['waterCount']++;
      }

      // Proceed to the next stage if it's not in the "dead" state
      if (crops[index]['stage'] > 0 && crops[index]['stage'] < 4) {
        crops[index]['stage']++;
        score += 10; // Increment score when a crop progresses
      } else if (crops[index]['stage'] == 4) {
        crops[index]['stage'] = 5; // Set the stage to "harvested"
        score += 20; // Points for harvesting a crop
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        Text('Farm Game - Score: $score'), // Display score in the app bar
      ),
      body: GestureDetector(
        onTapDown: (TapDownDetails details) {
          final position = details.localPosition;
          double x = position.dx / MediaQuery.of(context).size.width;
          double y = position.dy / MediaQuery.of(context).size.height;
          if (crops.isEmpty || crops.last['stage'] > 1) {
            placeCrop(x, y); // Place a new crop at the tapped position
          }
        },
        child: Stack(
          children: [
            // Background Image
            if (backgroundImageUrl != null)
              Positioned.fill(
                child: Image.network(
                  backgroundImageUrl!,
                  fit: BoxFit.cover,
                ),
              ),
            // Display all crops
            ...crops.map((crop) {
              return Positioned(
                top: crop['y'] * MediaQuery.of(context).size.height - 25,
                left: crop['x'] * MediaQuery.of(context).size.width - 25,
                child: crop['stage'] == 1 && soilSpriteUrl != null
                    ? Image.network(
                  soilSpriteUrl!,
                  width: 50,
                  height: 50,
                )
                    : crop['stage'] == 2 && growingSpriteUrl != null
                    ? Image.network(
                  growingSpriteUrl!,
                  width: 50,
                  height: 50,
                )
                    : crop['stage'] == 3 && wateringSpriteUrl != null
                    ? Image.network(
                  wateringSpriteUrl!,
                  width: 50,
                  height: 50,
                )
                    : crop['stage'] == 4 && fullyGrownSpriteUrl != null
                    ? Image.network(
                  fullyGrownSpriteUrl!,
                  width: 50,
                  height: 50,
                )
                    : crop['stage'] == 5 // harvested state
                    ? Image.network(
                  harvestedSpriteUrl!,
                  width: 50,
                  height: 50,
                )
                    : crop['stage'] == 6 // dead state
                    ? Text(
                  '❌',
                  style: TextStyle(
                    fontSize:
                    30, // Adjust the size as needed
                    color: Colors
                        .red, // Optional: color for emphasis
                  ),
                )
                    : Container(),
              );
            }).toList(),
            // Character Sprite
            if (characterSpriteUrl != null)
              Positioned(
                top: characterY * MediaQuery.of(context).size.height,
                left: characterX * MediaQuery.of(context).size.width,
                child: Image.network(
                  characterSpriteUrl!,
                  width: 50,
                  height: 50,
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // First Row: + icon, up arrow, water icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  onPressed: () {
                    final position = MediaQuery.of(context).size;
                    placeCrop(characterX + 0.05, characterY + 0.05);
                  },
                  child: Icon(Icons.add),
                ),
                FloatingActionButton(
                  onPressed: () => moveCharacter('up'),
                  child: Icon(Icons.arrow_upward),
                ),
                FloatingActionButton(
                  onPressed: () {
                    if (crops.isNotEmpty) {
                      progressCropStage(crops.length - 1);
                    }
                  },
                  child: Icon(Icons.water_drop),
                ),
              ],
            ),
            SizedBox(height: 16), // Space between rows
            // Second Row: left arrow, down arrow, right arrow
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  onPressed: () => moveCharacter('left'),
                  child: Icon(Icons.arrow_left),
                ),
                FloatingActionButton(
                  onPressed: () => moveCharacter('down'),
                  child: Icon(Icons.arrow_downward),
                ),
                FloatingActionButton(
                  onPressed: () => moveCharacter('right'),
                  child: Icon(Icons.arrow_right),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}