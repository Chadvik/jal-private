import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';

class RainwaterGameScreen extends StatefulWidget {
  @override
  _RainwaterGameScreenState createState() => _RainwaterGameScreenState();
}

class _RainwaterGameScreenState extends State<RainwaterGameScreen> {
  late img.Image originalImage;
  bool isLoading = true;
  late List<img.Image> imageParts = [];
  late List<int> pieceOrder; // Tracks the current order of puzzle pieces
  int? firstSelectedIndex; // To track the first selected tile for swapping

  @override
  void initState() {
    super.initState();
    fetchImageFromFirestore();
  }

  Future<void> fetchImageFromFirestore() async {
    try {
      DocumentSnapshot documentSnapshot = await FirebaseFirestore.instance
          .collection('rainwatergame')
          .doc('rainwater')
          .get();

      if (documentSnapshot.exists) {
        String imageURL = documentSnapshot['imageURL'];
        await loadImage(imageURL);
      } else {
        throw Exception('Document not found');
      }
    } catch (e) {
      print('Error fetching image from Firestore: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadImage(String imageURL) async {
    try {
      final ByteData data =
      await NetworkAssetBundle(Uri.parse(imageURL)).load('');
      final Uint8List bytes = data.buffer.asUint8List();
      originalImage = img.decodeImage(bytes)!;
      splitImageIntoGrid();
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Error loading image: $e');
    }
  }

  void splitImageIntoGrid() {
    int width = originalImage.width;
    int height = originalImage.height;

    int tileWidth = (width / 4).floor();
    int tileHeight = (height / 3).floor();

    imageParts = [];
    for (int y = 0; y < 3; y++) {
      for (int x = 0; x < 4; x++) {
        int startX = x * tileWidth;
        int startY = y * tileHeight;
        int cropWidth = (x == 3) ? (width - startX) : tileWidth;
        int cropHeight = (y == 2) ? (height - startY) : tileHeight;

        img.Image part =
        img.copyCrop(originalImage, startX, startY, cropWidth, cropHeight);
        imageParts.add(part);
      }
    }

    pieceOrder = List<int>.generate(imageParts.length, (index) => index);
    shufflePieces(); // Initial shuffle
  }

  void shufflePieces() {
    final random = Random();
    pieceOrder.shuffle(random);
    setState(() {});
  }

  void onTileTapped(int index) {
    if (firstSelectedIndex == null) {
      // Select the first tile
      setState(() {
        firstSelectedIndex = index;
      });
    } else {
      // Swap the first selected tile with the second tile
      setState(() {
        final temp = pieceOrder[firstSelectedIndex!];
        pieceOrder[firstSelectedIndex!] = pieceOrder[index];
        pieceOrder[index] = temp;

        // Reset the selection
        firstSelectedIndex = null;
      });

      // Check if the puzzle is completed
      checkCompletion();
    }
  }

  void checkCompletion() {
    for (int i = 0; i < pieceOrder.length; i++) {
      if (pieceOrder[i] != i) {
        return; // Puzzle is not complete
      }
    }
    showCompletionDialog();
  }

  void showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Puzzle Completed!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Congratulations!'),
              SizedBox(height: 8), // Adds space between the text
              Text(
                  'You have learnt a new thing today --> "Rainwater Harvesting"'),
              SizedBox(height: 8),
              Text(
                '"Thousands have lived without love, not one without water"',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  shufflePieces(); // Option to reshuffle and play again
                });
              },
              child: Text('Play Again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Loading Puzzle..."),
        ),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Rainwater Puzzle Game"),
      ),
      body: Center(
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            childAspectRatio: 1.5,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: pieceOrder.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => onTileTapped(index),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                      color: firstSelectedIndex == index
                          ? Colors.red
                          : Colors.black),
                ),
                child: Image.memory(
                  Uint8List.fromList(
                      img.encodeJpg(imageParts[pieceOrder[index]])),
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}