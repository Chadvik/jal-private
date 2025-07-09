import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SearchedReelDetail extends StatefulWidget {
  final String reelId;

  const SearchedReelDetail({super.key, required this.reelId});

  @override
  _SearchedReelDetailState createState() => _SearchedReelDetailState();
}

class _SearchedReelDetailState extends State<SearchedReelDetail> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  VideoPlayerController? _videoController;
  String? _caption;

  @override
  void initState() {
    super.initState();
    _fetchReelDetails();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _fetchReelDetails() async {
    try {
      // Fetch reel document from Firestore
      DocumentSnapshot reelSnapshot =
      await _firestore.collection('reels').doc(widget.reelId).get();

      if (reelSnapshot.exists) {
        final reelData = reelSnapshot.data() as Map<String, dynamic>;
        setState(() {
          _caption = reelData['caption'];
          _videoController = VideoPlayerController.network(reelData['videoUrl'])
            ..initialize().then((_) {
              setState(() {});
              _videoController?.play();
            });
        });
      }
    } catch (e) {
      print("Error fetching reel details: $e");
    }
  }

  Future<void> _reportReel() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print("User not logged in.");
        return;
      }

      final reelDoc = _firestore.collection('reels').doc(widget.reelId);
      final reelSnapshot = await reelDoc.get();

      if (reelSnapshot.exists) {
        // Increment the reportCount field in Firestore
        await reelDoc.update({
          'reportCount': FieldValue.increment(1),
        });
        print("Reel reported successfully!");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reported successfully.')),
        );
      }
    } catch (e) {
      print("Error reporting reel: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reel Details"),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'report') {
                _reportReel();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'report',
                child: Text('Report this content'),
              ),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: _videoController != null && _videoController!.value.isInitialized
          ? Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(_videoController!),
          Positioned(
            bottom: 20,
            left: 20,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.all(8),
              color: Colors.black54,
              child: Text(
                _caption ?? "",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          ),
        ],
      )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}