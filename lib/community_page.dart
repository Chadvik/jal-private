import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:intl/intl.dart';

class CommunityPage extends StatelessWidget {
  final String? highlightPostId;

  const CommunityPage({this.highlightPostId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Community Forum'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CreatePostPage()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('community_posts')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final posts = snapshot.data!.docs;

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              final isHighlighted = post.id == highlightPostId;

              return PostCard(post: post, isHighlighted: isHighlighted);
            },
          );
        },
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  final QueryDocumentSnapshot post;
  final bool isHighlighted;

  const PostCard({required this.post, required this.isHighlighted});

  Future<String> _fetchUserName(String userId) async {
    final userDoc =
    await FirebaseFirestore.instance.collection('users').doc(userId).get();
    if (userDoc.exists) {
      final firstName = userDoc['first_name'] ?? '';
      final lastName = userDoc['last_name'] ?? '';
      return '$firstName $lastName';
    }
    return 'Anonymous';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isLiked = post['likes'].contains(user?.uid);

    return FutureBuilder<String>(
      future: _fetchUserName(post['userId']),
      builder: (context, snapshot) {
        final userName = snapshot.data ?? 'Loading...';
        final timestamp = post['timestamp']?.toDate();
        final formattedTimestamp = timestamp != null
            ? _formatTimestamp(timestamp)
            : 'Loading...';

        return Card(
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
          color: isHighlighted ? Colors.yellow[100] : Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Colors.blueAccent,
                        child: Text(
                          userName.isNotEmpty ? userName[0] : '?',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(
                        userName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        formattedTimestamp,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IconButton(
                        icon: Icon(Icons.more_vert, color: Colors.grey),
                        onPressed: () => _reportPost(post.id, context),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: Text(
                    post['caption'] ?? '',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
                SizedBox(height: 8),
                if (post['imageUrl'] != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(post['imageUrl']!),
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.favorite,
                            color: isLiked ? Colors.red : Colors.grey,
                          ),
                          onPressed: () => _toggleLike(post.id, isLiked),
                        ),
                        Text(
                          '${post['likes'].length}',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      icon: Icon(Icons.chat_bubble_outline, size: 20),
                      label: Text('Comment'),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                CommentsPage(postId: post.id)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    if (difference.inDays > 0) {
      return DateFormat('MM/dd/yyyy').format(timestamp);
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  Future<void> _toggleLike(String postId, bool isLiked) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final postRef =
    FirebaseFirestore.instance.collection('community_posts').doc(postId);
    if (isLiked) {
      await postRef.update({
        'likes': FieldValue.arrayRemove([user.uid]),
      });
    } else {
      await postRef.update({
        'likes': FieldValue.arrayUnion([user.uid]),
      });
    }
  }

  Future<void> _reportPost(String postId, BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    showDialog(
      context: context,
      builder: (context) {
        TextEditingController reasonController = TextEditingController();
        return AlertDialog(
          title: Text("Report Post"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: reasonController,
                decoration: InputDecoration(
                  labelText: 'Reason for reporting',
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                final reason = reasonController.text.trim();
                if (reason.isNotEmpty) {
                  FirebaseFirestore.instance.collection('reports').add({
                    'postId': postId,
                    'userId': user.uid,
                    'reason': reason,
                    'timestamp': FieldValue.serverTimestamp(),
                  });

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Post reported successfully.')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please provide a reason.')),
                  );
                }
              },
              child: Text("Report"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
          ],
        );
      },
    );
  }
}

class CreatePostPage extends StatefulWidget {
  @override
  _CreatePostPageState createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final TextEditingController _captionController = TextEditingController();
  File? _image;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() {
        _image = File(pickedImage.path);
      });
    }
  }

  Future<void> _createPost() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    String? imageUrl;
    if (_image != null) {
      final storageRef = FirebaseStorage.instance
          .ref().child('post_images/${DateTime.now()}.jpg');
      await storageRef.putFile(_image!);
      imageUrl = await storageRef.getDownloadURL();
    }

    await FirebaseFirestore.instance.collection('community_posts').add({
      'caption': _captionController.text,
      'userId': user.uid,
      'timestamp': FieldValue.serverTimestamp(),
      'imageUrl': imageUrl,
      'likes': [],
    });

    _captionController.clear();
    setState(() {
      _image = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Post created successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Post'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _captionController,
              decoration: InputDecoration(
                labelText: 'Write something...',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            SizedBox(height: 16),
            if (_image != null)
              Column(
                children: [
                  Image.file(_image!, height: 200, fit: BoxFit.cover),
                  TextButton(
                    onPressed: () => setState(() => _image = null),
                    child: Text('Remove Image'),
                  ),
                ],
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  icon: Icon(Icons.image),
                  label: Text('Add Image'),
                  onPressed: _pickImage,
                ),
                ElevatedButton(
                  onPressed: _createPost,
                  child: Text('Post'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CommentsPage extends StatelessWidget {
  final String postId;

  const CommentsPage({required this.postId});

  @override
  Widget build(BuildContext context) {
    final TextEditingController commentController = TextEditingController();

    Future<String> _fetchUserName(String userId) async {
      final userDoc =
      await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (userDoc.exists) {
        final firstName = userDoc['first_name'] ?? '';
        final lastName = userDoc['last_name'] ?? '';
        return '$firstName $lastName';
      }
      return 'Anonymous';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Comments'),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('community_posts')
                  .doc(postId)
                  .collection('comments')
                  .orderBy('timestamp')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }
                final comments = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    final userId = comment['userId'];

                    return FutureBuilder<String>(
                      future: _fetchUserName(userId),
                      builder: (context, nameSnapshot) {
                        if (!nameSnapshot.hasData) {
                          return ListTile(
                            title: Text('Loading...'),
                            subtitle: Text(comment['text']),
                          );
                        }
                        return ListTile(
                          title: Text(nameSnapshot.data!),
                          subtitle: Text(comment['text']),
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
                    controller: commentController,
                    decoration: InputDecoration(
                      hintText: 'Write a comment...',
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null && commentController.text.isNotEmpty) {
                      await FirebaseFirestore.instance
                          .collection('community_posts')
                          .doc(postId)
                          .collection('comments')
                          .add({
                        'text': commentController.text,
                        'userId': user.uid,
                        'timestamp': FieldValue.serverTimestamp(),
                      });
                      commentController.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}