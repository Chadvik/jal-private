import 'package:flutter/material.dart';
import 'crop_journey_dashboard.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jal/home_page.dart';
import 'package:jal/feedback_page.dart';
import 'package:video_player/video_player.dart';
import 'game_page.dart';
import 'post_screen.dart';
import 'jal_sanchay_page.dart';
import 'reels_page.dart';
import 'community_page.dart';
import 'signup_page.dart';
import 'search_page.dart';
import 'home_content_detail_page.dart';
import 'profile_page.dart';
import 'contact_us_page.dart';
import 'about_us_page.dart';
import 'leaderboard_page.dart';
import 'rewards_page.dart';

class cropPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Beginner Farming',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0xFF1E90FF), // Use Dodger Blue
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Welcome to Beginner Farming!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Image.asset(
            'assets/farming_intro.jpg',
            height: 200,
            fit: BoxFit.cover,
          ),
          SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Choose your crop type to begin your farming journey.',
              style: TextStyle(fontSize: 18),
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                CropCard(
                  title: 'Fruits',
                  imagePath: 'assets/fruits.png',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CropSelectionPage(category: 'Fruits'),
                    ),
                  ),
                ),
                CropCard(
                  title: 'Flowers',
                  imagePath: 'assets/flowers.png',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CropSelectionPage(category: 'Flowers'),
                    ),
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

class CropCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final VoidCallback onTap;

  const CropCard({
    required this.title,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        elevation: 4,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              height: 80,
              width: 80,
              fit: BoxFit.cover,
            ),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class CropSelectionPage extends StatelessWidget {
  final String category;

  const CropSelectionPage({required this.category});

  @override
  Widget build(BuildContext context) {
    final crops = category == 'Fruits'
        ? ['Apple', 'Banana', 'Mango']
        : ['Rose', 'Tulip', 'Lily'];

    return Scaffold(
      appBar: AppBar(
        title: Text('$category Selection'),
      ),
      body: ListView.builder(
        itemCount: crops.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(crops[index]),
            trailing: Icon(Icons.arrow_forward),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      CropJourneyDashboard(cropName: crops[index]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
class PictureOfTheDay extends StatefulWidget {
  const PictureOfTheDay({super.key});

  @override
  State<PictureOfTheDay> createState() => _PictureOfTheDayState();
}

class _PictureOfTheDayState extends State<PictureOfTheDay> {
  File? _image;
  final ImagePicker _picker = ImagePicker();

  Future<void> _selectImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    setState(() {
      if (image != null) {
        _image = File(image.path);
      } else {
        _image = null;
      }
    });
  }

  Future<void> _uploadImage() async {
    if (_image != null) {
      final String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final Reference reference =
          FirebaseStorage.instance.ref('pic_beg/$fileName');
      await reference.putFile(_image!);
      final String downloadUrl = await reference.getDownloadURL();
      await FirebaseFirestore.instance.collection('pic_beg').add({
        'imageURL': downloadUrl,
      });
      setState(() {
        _image = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Picture of the Day',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _selectImage,
                child: Text('Select Image'),
              ),
              ElevatedButton(
                onPressed: _uploadImage,
                child: Text('Upload Image'),
              ),
              _image != null
                  ? Image.file(_image!, width: 100, height: 100)
                  : Text('No Image Selected'),
            ],
          ),
        ),
      ],
    );
  }
}

class TutorialBox extends StatefulWidget {
  const TutorialBox({super.key});

  @override
  _TutorialBoxState createState() => _TutorialBoxState();
}

class _TutorialBoxState extends State<TutorialBox> {
  String? _videoUrl;

  @override
  void initState() {
    super.initState();
    _fetchVideoUrl();
  }

  Future<void> _fetchVideoUrl() async {
    final doc = await FirebaseFirestore.instance
        .collection('video_beg')
        .doc('tutorial_video')
        .get();

    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      setState(() {
        _videoUrl = data['videoURL']; // Make sure the field name is correct
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // If videoUrl is null, show a loading indicator.
    if (_videoUrl == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heading and Description
          const Text(
            "Tutorial -->\nMy water saving journey\nHDBDJHB DUSBDUD DHUHUWS D",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            "In this video, learn how to save water effectively in everyday life.",
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),

          // Video Player
          VideoPlayerWidget(videoUrl: _videoUrl!),
        ],
      ),
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerWidget({Key? key, required this.videoUrl}) : super(key: key);

  @override
  _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.videoUrl)
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.value.isInitialized) {
      return AspectRatio(
        aspectRatio: _controller.value.aspectRatio,
        child: VideoPlayer(_controller),
      );
    } else {
      return const Center(child: CircularProgressIndicator());
    }
  }
}