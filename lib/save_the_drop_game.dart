import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SaveTheDropGame extends StatefulWidget {
  const SaveTheDropGame({super.key});

  @override
  _SaveTheDropGameState createState() => _SaveTheDropGameState();
}

class _SaveTheDropGameState extends State<SaveTheDropGame> {
  List<WaterDrop> waterDrops = [];
  int score = 0;
  int wastedDrops = 0;
  late Timer gameTimer;
  double bucketX = 0.5; // Bucket's horizontal position (0 to 1)
  final double bucketWidth = 200; // Width of the bucket
  final double bucketHeight = 100; // Height of the bucket

  // Image URLs for sprites
  String? backgroundImageUrl;
  String? blueDropImageUrl;
  String? pinkDropImageUrl;
  String? yellowDropImageUrl;
  String? bucketImageUrl;

  @override
  void initState() {
    super.initState();
    loadSprites();
  }

  @override
  void dispose() {
    gameTimer.cancel();
    super.dispose();
  }

  Future<void> loadSprites() async {
    try {
      final spriteData =
      await FirebaseFirestore.instance.collection('savethedrop').get();
      setState(() {
        backgroundImageUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'background')['imageURL'];
        blueDropImageUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'blueDrop')['imageURL'];
        pinkDropImageUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'pinkDrop')['imageURL'];
        yellowDropImageUrl = spriteData.docs
            .firstWhere((doc) => doc.id == 'yellowDrop')['imageURL'];
        bucketImageUrl =
        spriteData.docs.firstWhere((doc) => doc.id == 'bucket')['imageURL'];
      });
      startGame();
    } catch (e) {
      print("Error loading sprites: $e");
    }
  }

  int generateRandomNumber(int min, int max) {
    return min + (DateTime.now().millisecondsSinceEpoch % (max - min + 1));
  }

  void startGame() {
    gameTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        if (timer.tick % 20 == 0) {
          // Generate a random number for water drop type selection
          int randomDropType = generateRandomNumber(0, 2);
          String? dropImageUrl;
          if (randomDropType == 0) {
            dropImageUrl = blueDropImageUrl;
          } else if (randomDropType == 1) {
            dropImageUrl = pinkDropImageUrl;
          } else {
            dropImageUrl = yellowDropImageUrl;
          }

          if (dropImageUrl != null) {
            waterDrops.add(WaterDrop(
              position: Offset(
                generateRandomNumber(
                    0, MediaQuery.of(context).size.width.toInt())
                    .toDouble(),
                0, // Start at the top of the screen
              ),
              speed: 5.0,
              imageUrl: dropImageUrl,
            ));
          }
        }

        moveWaterDrops();

        if (wastedDrops >= 10) {
          endGame();
        }
      });
    });
  }

  void moveWaterDrops() {
    List<WaterDrop> toRemove = [];
    for (var drop in waterDrops) {
      // Move the drop downward
      drop.position = Offset(drop.position.dx, drop.position.dy + drop.speed);

      // Bucket boundaries
      double bucketLeft =
          bucketX * MediaQuery.of(context).size.width - bucketWidth / 2;
      double bucketRight =
          bucketX * MediaQuery.of(context).size.width + bucketWidth / 2;
      double bucketTop = MediaQuery.of(context).size.height - bucketHeight;
      double bucketBottom = MediaQuery.of(context).size.height;

      // Check if the drop is collected by the bucket
      if (drop.position.dy >= bucketTop &&
          drop.position.dy <=
              bucketBottom && // Drop is within the bucket's vertical range
          drop.position.dx >= bucketLeft &&
          drop.position.dx <= bucketRight) {
        // Drop is within the bucket's horizontal range
        score += 10; // Award points for collecting the drop
        toRemove.add(drop); // Remove the drop
      }

      // Check if the drop has fallen past the bottom of the screen
      if (drop.position.dy > bucketBottom) {
        wastedDrops++; // Count it as wasted
        toRemove.add(drop); // Remove the drop
      }
    }

    // Remove collected and wasted drops from the list
    waterDrops.removeWhere((drop) => toRemove.contains(drop));
  }

  void endGame() {
    gameTimer.cancel();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Game Over!"),
        content:
        Text("Your final score is $score.\nDrops wasted: $wastedDrops."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              resetGame();
            },
            child: const Text("Play Again"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text("Exit"),
          ),
        ],
      ),
    );
  }

  void resetGame() {
    setState(() {
      score = 0;
      wastedDrops = 0;
      waterDrops.clear();
    });
    startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Save the Drops"),
      ),
      body: backgroundImageUrl == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              backgroundImageUrl!,
              fit: BoxFit.cover,
            ),
          ),
          // Water drops
          ...waterDrops.map((drop) {
            return Positioned(
              left: drop.position.dx,
              top: drop.position.dy,
              child: Image.network(
                drop.imageUrl!,
                width: 30,
                height: 30,
              ),
            );
          }),
          // Bucket
          Positioned(
            bottom: 50,
            left: bucketX * MediaQuery.of(context).size.width -
                bucketWidth / 2,
            child: GestureDetector(
              onHorizontalDragUpdate: (details) {
                setState(() {
                  bucketX += details.delta.dx /
                      MediaQuery.of(context).size.width;
                  bucketX = bucketX.clamp(0.0, 1.0);
                });
              },
              child: Image.network(
                bucketImageUrl!,
                width: bucketWidth,
                height: bucketHeight,
              ),
            ),
          ),
          // Score and Wasted Drops Counter
          Positioned(
            top: 20,
            left: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Score: $score",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Wasted Drops: $wastedDrops",
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WaterDrop {
  Offset position;
  final double speed;
  final String? imageUrl;

  WaterDrop({
    required this.position,
    this.speed = 5.0,
    this.imageUrl,
  });
}

void main() {
  runApp(const MaterialApp(
    home: SaveTheDropGame(),
    debugShowCheckedModeBanner: false,
  ));
}