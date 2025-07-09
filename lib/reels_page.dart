import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';

class ReelsPage extends StatefulWidget {
  final String? initialReelId;

  const ReelsPage({super.key, this.initialReelId});

  @override
  _ReelsPageState createState() => _ReelsPageState();
}

class _ReelsPageState extends State<ReelsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late PageController _pageController;
  late List<VideoPlayerController> _videoControllers;
  int _currentIndex = 0;
  bool _isInitialized = false;
  List<QueryDocumentSnapshot> _reels = [];
  final Map<String, bool> _likedReels = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _videoControllers = [];
    _fetchLikedReels();  // Fetch liked reels when the page loads
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (var controller in _videoControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _initializeVideos() async {
    if (_reels.isEmpty) return;

    for (var reel in _reels) {
      final videoUrl = reel['videoUrl'];
      final controller = VideoPlayerController.network(videoUrl)
        ..initialize().then((_) {
          setState(() {
            _isInitialized = true;
          });
        });
      _videoControllers.add(controller);
    }

    if (widget.initialReelId != null) {
      final initialIndex = _reels.indexWhere((reel) => reel.id == widget.initialReelId);
      if (initialIndex != -1) {
        _pageController.jumpToPage(initialIndex);
        _currentIndex = initialIndex;
        _videoControllers[_currentIndex].play();
      }
    } else if (_videoControllers.isNotEmpty) {
      _videoControllers.first.play();
    }
  }

  void _onPageChanged(int index) {
    if (_currentIndex != index) {
      setState(() {
        _videoControllers[_currentIndex].pause();
        _currentIndex = index;
        _videoControllers[_currentIndex].play();
      });
    }
  }

  Future<void> _fetchLikedReels() async {
    final user = _auth.currentUser;

    if (user == null) return;

    final userId = user.uid;

    try {
      // Get all liked reels for the current user
      final likedReelsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('likedReels')
          .get();

      final likedReels = likedReelsSnapshot.docs.map((doc) => doc.id).toSet();

      setState(() {
        // Update the _likedReels map
        for (var reel in _reels) {
          final reelId = reel.id;
          _likedReels[reelId] = likedReels.contains(reelId);
        }
      });
    } catch (e) {
      print('Error fetching liked reels: $e');
    }
  }

  Future<void> _handleLike(String reelId) async {
    final user = _auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need to be logged in to like a reel.')),
      );
      return;
    }

    final userId = user.uid;
    final reelRef = _firestore.collection('reels').doc(reelId);
    final likesRef = reelRef.collection('likes').doc(userId);

    // Check if the user has already liked the reel
    final likeSnapshot = await likesRef.get();

    if (!likeSnapshot.exists) {
      setState(() {
        _likedReels[reelId] = true; // Optimistic UI update
      });

      await _firestore.runTransaction((transaction) async {
        final reelSnapshot = await transaction.get(reelRef);

        if (reelSnapshot.exists) {
          final currentLikes = reelSnapshot.data()?['likes'] ?? 0;
          transaction.update(reelRef, {'likes': currentLikes + 1});
          transaction.set(likesRef, {'likedAt': Timestamp.now()});

          // Save the liked reel for the user in the 'likedReels' collection
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('likedReels')
              .doc(reelId)
              .set({});
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have already liked this reel.')),
      );
    }
  }

  void _handleDoubleTap(String reelId) {
    if (_likedReels[reelId] == true) return;
    _handleLike(reelId);
  }

  Future<void> _addComment(String reelId, String comment) async {
    final user = _auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need to be logged in to comment.')),
      );
      return;
    }

    final commentsRef = _firestore.collection('reels').doc(reelId).collection('comments');
    await commentsRef.add({
      'userId': user.uid,  // Add userId here
      'userName': user.displayName ?? 'Anonymous',  // Optional: Add user's name
      'comment': comment,
      'timestamp': Timestamp.now(),
    });
  }

  final Map<String, bool> _reportedReels = {};  // Tracks the reported status for each reel

  bool _isReported(String reelId) {
    return _reportedReels[reelId] ?? false;  // Return true if reported, otherwise false
  }

  Future<void> _reportReel(String reelId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need to be logged in to report a reel.')),
      );
      return;
    }

    final reportsRef = FirebaseFirestore.instance
        .collection('reels')
        .doc(reelId)
        .collection('reports')
        .doc(user.uid);

    final reportSnapshot = await reportsRef.get();

    if (!reportSnapshot.exists) {
      // Report the reel and change the icon color to red
      await reportsRef.set({'reportedAt': Timestamp.now()});

      setState(() {
        _reportedReels[reelId] = true;  // Mark as reported
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reel reported successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have already reported this reel.')),
      );
    }
  }

  Future<void> _postReel(String videoUrl, String caption) async {
    final user = _auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need to be logged in to post a reel.')),
      );
      return;
    }

    final userId = user.uid;
    final reelsRef = _firestore.collection('reels');

    // Add the new reel with the userId
    await reelsRef.add({
      'videoUrl': videoUrl,
      'caption': caption,
      'timestamp': Timestamp.now(),
      'userId': userId,  // Automatically add the userId when the reel is posted
      'likes': 0,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reel posted successfully!')),
    );
  }

  // Future<Map<String, String>> _fetchUserDetails(String userId) async {
  //   final userDoc =
  //   await FirebaseFirestore.instance.collection('users').doc(userId).get();
  //   if (userDoc.exists) {
  //     final firstName = userDoc['first_name'] ?? '';
  //     final lastName = userDoc['last_name'] ?? '';
  //     final profilePicUrl = userDoc['profilePicUrl'] ?? '';
  //     return {'name': '$firstName $lastName', 'profilePicUrl': profilePicUrl};
  //   }
  //   return {'name': 'Anonymous', 'profilePicUrl': ''};
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('reels').orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          _reels = snapshot.data!.docs;

          if (!_isInitialized && _reels.isNotEmpty) {
            _initializeVideos();
          }

          return PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            onPageChanged: _onPageChanged,
            itemCount: _reels.length,
            itemBuilder: (context, index) {
              final reel = _reels[index];
              final reelId = reel.id;
              final reelData = reel.data() as Map<String, dynamic>;
              final videoUrl = reelData['videoUrl'];
              final caption = reelData['caption'];
              final likes = reelData['likes'] ?? 0;
              final isLiked = _likedReels[reelId] ?? false;
              final userId = reelData['userId'];

              if (_videoControllers.length > index && _videoControllers[index].value.isInitialized) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      onDoubleTap: () => _handleDoubleTap(reelId),
                      child: VideoPlayer(_videoControllers[index]),
                    ),
                    //
                    Positioned(
                      bottom: 40,
                      left: 20,
                      right: 20,
                      child: FutureBuilder<DocumentSnapshot>(
                        future: _firestore.collection('users').doc(userId).get(),
                        builder: (context, userSnapshot) {
                          if (!userSnapshot.hasData) {
                            return const SizedBox.shrink(); // No data yet
                          }

                          final userData = userSnapshot.data!.data() as Map<String, dynamic>;
                          final firstName = userData['first_name'] ?? '';
                          final lastName = userData['last_name'] ?? '';
                          final userName = '$firstName $lastName';

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.blueAccent,
                                    child: Text(
                                      userName.isNotEmpty ? userName[0] : '?',
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    userName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                caption,
                                style: const TextStyle(color: Colors.white, fontSize: 16),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    // Positioned(
                    //   bottom: 20,
                    //   left: 20,
                    //   child: Text(
                    //     caption,
                    //     style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    //   ),
                    // ),
                    Positioned(
                      bottom: 80, // Add some space from the bottom for icons
                      right: 20,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,  // Align to the bottom
                        children: [
                          IconButton(
                            icon: Icon(
                              isLiked ? Icons.favorite : Icons.favorite_border,
                              color: isLiked ? Colors.red : Colors.white,
                              size: 40,
                            ),
                            onPressed: () => _handleLike(reelId),
                          ),
                          Text(
                            "$likes",
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 20),
                          IconButton(
                            icon: const Icon(Icons.comment, color: Colors.white, size: 40),
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (context) {
                                  return CommentsSection(reelId: reelId);
                                },
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.share, color: Colors.white, size: 40),
                            onPressed: () => Share.share('Check out this reel: $videoUrl'),
                          ),
                          const SizedBox(height: 20),
                          IconButton(
                            icon: Icon(
                              Icons.flag,
                              color: _isReported(reelId) ? Colors.red : Colors.white,  // Red when reported, white when not
                              size: 40,
                            ),
                            onPressed: () => _reportReel(reelId),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          );
        },
      ),
    );
  }
}

class CommentsSection extends StatefulWidget {
  final String reelId;

  const CommentsSection({super.key, required this.reelId});

  @override
  _CommentsSectionState createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final TextEditingController _commentController = TextEditingController();

  Future<void> _addComment(String comment) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need to be logged in to comment.')),
      );
      return;
    }

    final commentsRef = FirebaseFirestore.instance
        .collection('reels')
        .doc(widget.reelId)
        .collection('comments');

    await commentsRef.add({
      'userId': user.uid,
      'comment': comment,
      'timestamp': Timestamp.now(),
    });

    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.5,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              Container(
                height: 5,
                width: 40,
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('reels')
                      .doc(widget.reelId)
                      .collection('comments')
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final comments = snapshot.data!.docs;

                    if (comments.isEmpty) {
                      return const Center(
                        child: Text(
                          'No comments yet. Be the first to comment!',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final commentData = comments[index].data() as Map<String, dynamic>;
                        final userId = commentData['userId'] as String;
                        final comment = commentData['comment'] as String;
                        final timestamp = (commentData['timestamp'] as Timestamp).toDate();

                        return FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
                          builder: (context, userSnapshot) {
                            if (!userSnapshot.hasData) {
                              return const ListTile(
                                title: Text('Loading...'),
                              );
                            }

                            final userData = userSnapshot.data!.data() as Map<String, dynamic>;
                            final firstName = userData['first_name'] ?? '';
                            final lastName = userData['last_name'] ?? '';
                            final userName = '$firstName $lastName';

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blueAccent,
                                child: Text(
                                  userName.isNotEmpty ? userName[0] : '?',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(
                                userName,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(comment),
                              trailing: Text(
                                '${timestamp.hour}:${timestamp.minute}',
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        decoration: InputDecoration(
                          hintText: 'Add a comment...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade200,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.send, color: Theme.of(context).primaryColor),
                      onPressed: () {
                        if (_commentController.text.isNotEmpty) {
                          _addComment(_commentController.text.trim());
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}