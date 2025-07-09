import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'searched_reel_detail.dart'; // Import the reel detail page
// import 'package:video_thumbnail/video_thumbnail.dart';
// import 'package:path_provider/path_provider.dart';
// import 'dart:io';


class ProfilePage extends StatefulWidget {
  final String userId;
  const ProfilePage({Key? key, required this.userId}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late String userId;
  int postCount = 0;

  @override
  void initState() {
    super.initState();
    userId =
        widget.userId; // Use the passed userId instead of getting from auth
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    // Get total post count (Reels + Community Posts)
    int reelsCount = (await _firestore
        .collection('reels')
        .where('userId', isEqualTo: userId)
        .get())
        .docs
        .length;
    int postsCount = (await _firestore
        .collection('community_posts')
        .where('userId', isEqualTo: userId)
        .get())
        .docs
        .length;

    setState(() {
      postCount = reelsCount + postsCount;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile")),
      body: FutureBuilder<DocumentSnapshot>(
        future: _firestore.collection('users').doc(userId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Center(child: Text("No user data found."));
          }

          var userData = snapshot.data!;
          String username =
              "${userData['first_name']} ${userData['last_name']}";

          return SingleChildScrollView(
            child: Column(
              children: [
                // Username
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    username,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),

                // Profile Picture and Counters
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // CircleAvatar(
                    //   radius: 40,
                    //   backgroundImage: userData['profilePictureUrl'] != null
                    //       ? NetworkImage(userData['profilePictureUrl'])
                    //       : AssetImage('assets/profile_picture.png'),
                    // ),
                    const CircleAvatar(
                      radius: 40,
                      backgroundImage: AssetImage(
                          'assets/profile_picture.png'), // Load from assets
                    ),
                    SizedBox(width: 20),
                    Column(
                      children: [
                        Text(
                          postCount.toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                        Text("Posts"),
                      ],
                    ),
                  ],
                ),

                // Edit and Share Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // Navigate to Edit Profile Page
                      },
                      child: Text("Edit Profile"),
                    ),
                    SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        // Share Profile functionality
                      },
                      child: Text("Share Profile"),
                    ),
                  ],
                ),

                // Posts and Reels Tab
                DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      TabBar(
                        tabs: [
                          Tab(icon: Icon(Icons.grid_on), text: "Posts"),
                          Tab(icon: Icon(Icons.video_library), text: "Reels"),
                        ],
                      ),
                      Container(
                        height: 400, // Adjust height as needed
                        child: TabBarView(
                          children: [
                            _buildPostsSection(),
                            _buildReelsSection(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('community_posts')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        var posts = snapshot.data!.docs;

        if (posts.isEmpty) return Center(child: Text("No posts available."));

        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            var post = posts[index];
            return FutureBuilder<DocumentSnapshot>(
              future: _firestore.collection('users').doc(post['userId']).get(),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return SizedBox(); // Placeholder while loading user data
                }
                if (!userSnapshot.hasData || userSnapshot.data == null) {
                  return Center(child: Text("User data unavailable"));
                }

                var userData = userSnapshot.data!;
                String username =
                    "${userData['first_name']} ${userData['last_name']}";

                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with User Info and Timestamp
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundImage:
                              AssetImage('assets/profile_picture.png'), // Replace with actual user profile picture if available
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    username,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  Text(
                                    post['timestamp'] != null
                                        ? timeAgo(
                                        (post['timestamp'] as Timestamp)
                                            .toDate())
                                        : "Just now",
                                    style:
                                    TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),

                        // Post Content
                        Text(
                          post['caption'] ?? "",
                          style: TextStyle(fontSize: 14),
                        ),
                        if (post['imageUrl'] != null) ...[
                          SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              post['imageUrl'],
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 200,
                            ),
                          ),
                        ],
                        SizedBox(height: 10),

                        // Action Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () {
                                print("Like clicked");
                              },
                              icon: Icon(Icons.thumb_up_alt_outlined),
                            ),
                            IconButton(
                              onPressed: () {
                                print("Comment clicked");
                              },
                              icon: Icon(Icons.comment_outlined),
                            ),
                            IconButton(
                              onPressed: () {
                                print("Share clicked");
                              },
                              icon: Icon(Icons.share_outlined),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }



  Widget _buildReelsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('reels')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        var reels = snapshot.data!.docs;

        if (reels.isEmpty) return Center(child: Text("No reels available."));

        return PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: reels.length,
          itemBuilder: (context, index) {
            var reel = reels[index];

            return FutureBuilder<DocumentSnapshot>(
              future: _firestore.collection('users').doc(reel['userId']).get(),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (!userSnapshot.hasData || userSnapshot.data == null) {
                  return Center(child: Text("User data unavailable"));
                }

                var userData = userSnapshot.data!;
                String username =
                    "${userData['first_name']} ${userData['last_name']}";

                return Stack(
                  children: [
                    // Background Video or Reel Content
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SearchedReelDetail(reelId: reel.id),
                            ),
                          );
                        },
                        child: Container(
                          color: Colors.black,
                          child: Center(
                            child: Icon(
                              Icons.play_circle_fill,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Overlay Content (Username, Timestamp, Actions)
                    Positioned(
                      bottom: 30,
                      left: 16,
                      right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Username and Timestamp
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundImage: AssetImage(
                                    'assets/profile_picture.png'), // Replace with actual user profile picture
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      username,
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          fontSize: 16),
                                    ),
                                    Text(
                                      reel['timestamp'] != null
                                          ? timeAgo((reel['timestamp']
                                      as Timestamp)
                                          .toDate())
                                          : "Just now",
                                      style: TextStyle(
                                          color: Colors.grey[300],
                                          fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),

                          // Reel Caption
                          Text(
                            reel['caption'] ?? "",
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                    // Action Buttons
                    Positioned(
                      right: 16,
                      bottom: 30,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: () {
                              print("Like clicked");
                            },
                            icon: Icon(Icons.thumb_up_alt_outlined,
                                color: Colors.white, size: 30),
                          ),
                          SizedBox(height: 16),
                          IconButton(
                            onPressed: () {
                              print("Comment clicked");
                            },
                            icon: Icon(Icons.comment_outlined,
                                color: Colors.white, size: 30),
                          ),
                          SizedBox(height: 16),
                          IconButton(
                            onPressed: () {
                              print("Share clicked");
                            },
                            icon: Icon(Icons.share_outlined,
                                color: Colors.white, size: 30),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
  //
  // Widget _buildReelsSection() {
  //   return StreamBuilder<QuerySnapshot>(
  //     stream: _firestore
  //         .collection('reels')
  //         .where('userId', isEqualTo: userId)
  //         .orderBy('timestamp', descending: true)
  //         .snapshots(),
  //     builder: (context, snapshot) {
  //       if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
  //       var reels = snapshot.data!.docs;
  //
  //       if (reels.isEmpty) return Center(child: Text("No reels available."));
  //
  //       return PageView.builder(
  //         scrollDirection: Axis.vertical,
  //         itemCount: reels.length,
  //         itemBuilder: (context, index) {
  //           var reel = reels[index];
  //           String videoUrl = reel['videoUrl'];
  //
  //           return FutureBuilder<String?>(
  //             future: _generateThumbnail(videoUrl),
  //             builder: (context, thumbnailSnapshot) {
  //               if (thumbnailSnapshot.connectionState ==
  //                   ConnectionState.waiting) {
  //                 return Center(child: CircularProgressIndicator());
  //               }
  //               if (!thumbnailSnapshot.hasData || thumbnailSnapshot.data == null) {
  //                 return Center(child: Text("Unable to load thumbnail."));
  //               }
  //
  //               return Stack(
  //                 children: [
  //                   // Background Thumbnail
  //                   Positioned.fill(
  //                     child: GestureDetector(
  //                       onTap: () {
  //                         Navigator.push(
  //                           context,
  //                           MaterialPageRoute(
  //                             builder: (context) =>
  //                                 SearchedReelDetail(reelId: reel.id),
  //                           ),
  //                         );
  //                       },
  //                       child: ClipRRect(
  //                         borderRadius: BorderRadius.circular(10),
  //                         child: Image.file(
  //                           File(thumbnailSnapshot.data!), // Thumbnail File
  //                           fit: BoxFit.cover,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //
  //                   // Overlay Content
  //                   Positioned(
  //                     bottom: 30,
  //                     left: 16,
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           "${reel['caption']}",
  //                           style: TextStyle(
  //                               color: Colors.white,
  //                               fontWeight: FontWeight.bold,
  //                               fontSize: 16),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ],
  //               );
  //             },
  //           );
  //         },
  //       );
  //     },
  //   );
  // }
  //
  // Future<String?> _generateThumbnail(String videoUrl) async {
  //   try {
  //     final thumbnailPath = await VideoThumbnail.thumbnailFile(
  //       video: videoUrl,
  //       thumbnailPath: (await getTemporaryDirectory()).path,
  //       imageFormat: ImageFormat.JPEG,
  //       quality: 75,
  //     );
  //     return thumbnailPath;
  //   } catch (e) {
  //     print("Error generating thumbnail: $e");
  //     return null;
  //   }
  // }



  String timeAgo(DateTime dateTime) {
    final duration = DateTime.now().difference(dateTime);

    if (duration.inMinutes < 1) return 'Just now';
    if (duration.inHours < 1) return '${duration.inMinutes} minutes ago';
    if (duration.inDays < 1) return '${duration.inHours} hours ago';
    if (duration.inDays < 7) return '${duration.inDays} days ago';
    if (duration.inDays < 30) return '${(duration.inDays / 7).floor()} weeks ago';
    if (duration.inDays < 365) return '${(duration.inDays / 30).floor()} months ago';

    return '${(duration.inDays / 365).floor()} years ago';
  }

}