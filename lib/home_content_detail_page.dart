import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:translator/translator.dart';

class HomeContentDetail extends StatefulWidget {
  final String contentId;
  final String collection;

  const HomeContentDetail({
    super.key,
    required this.contentId,
    required this.collection,
  });

  @override
  State<HomeContentDetail> createState() => _HomeContentDetailState();
}

class _HomeContentDetailState extends State<HomeContentDetail> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late DocumentSnapshot content;
  final TextEditingController _commentController = TextEditingController();
  final GoogleTranslator translator = GoogleTranslator();

  String userLanguage = 'en'; // Default language
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchContent();
    _fetchUserLanguage();
  }

  Future<void> _fetchContent() async {
    final doc = await _firestore
        .collection(widget.collection)
        .doc(widget.contentId)
        .get();
    setState(() {
      content = doc;
      isLoading = false;
    });
  }

  Future<void> _fetchUserLanguage() async {
    final user = _auth.currentUser;
    if (user != null) {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        userLanguage = userDoc['language'] ?? 'en';
      }
    }
  }

  Future<void> _toggleLike() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userId = user.uid;
    final data = content.data() as Map<String, dynamic>;

    final List<dynamic> likedBy = data['likedBy'] ?? [];
    final int currentLikes = data['likes'] ?? 0;

    if (likedBy.contains(userId)) {
      await _firestore
          .collection(widget.collection)
          .doc(widget.contentId)
          .update({
        'likedBy': FieldValue.arrayRemove([userId]),
        'likes': currentLikes > 0 ? FieldValue.increment(-1) : 0,
      });
    } else {
      await _firestore
          .collection(widget.collection)
          .doc(widget.contentId)
          .update({
        'likedBy': FieldValue.arrayUnion([userId]),
        'likes': FieldValue.increment(1),
      });
    }

    _fetchContent();
  }

  Future<void> _addComment(String comment) async {
    if (comment.trim().isEmpty) return;

    await _firestore
        .collection(widget.collection)
        .doc(widget.contentId)
        .update({
      'comments': FieldValue.arrayUnion([comment]),
    });
    _commentController.clear();
    _fetchContent();
  }

  Future<String> _translateText(String text) async {
    final translation =
        await translator.translate(text, from: 'en', to: userLanguage);
    return translation.text;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final data = content.data() as Map<String, dynamic>;
    final String contentText = data['description'] ??
        data['content'] ??
        localizations.noDetailsAvailable;
    final List<dynamic> likedBy = data['likedBy'] ?? [];
    final int currentLikes = data['likes'] ?? 0;
    final userId = _auth.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations.articleDetails,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              data['imageUrl'] ?? 'https://via.placeholder.com/150',
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16),
            FutureBuilder(
              future: _translateText(data['title'] ?? localizations.noTitle),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                    snapshot.data!,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 20),
                  );
                } else {
                  return const CircularProgressIndicator();
                }
              },
            ),
            const SizedBox(height: 8),
            FutureBuilder(
              future: _translateText(contentText),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(snapshot.data!);
                } else {
                  return const CircularProgressIndicator();
                }
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.thumb_up,
                    color: likedBy.contains(userId) ? Colors.blue : Colors.grey,
                  ),
                  onPressed: _toggleLike,
                ),
                FutureBuilder(
                  future:
                      _translateText('${currentLikes} ${localizations.likes}'),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return Text(snapshot.data!);
                    } else {
                      return const CircularProgressIndicator();
                    }
                  },
                ),
              ],
            ),
            const Divider(),
            FutureBuilder(
              future: _translateText(localizations.comments),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                    snapshot.data!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  );
                } else {
                  return const CircularProgressIndicator();
                }
              },
            ),
            ...List.generate(
              (data['comments']?.length ?? 0),
              (index) => FutureBuilder(
                future: _translateText(data['comments'][index]),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return ListTile(
                      leading: const Icon(Icons.comment, color: Colors.blue),
                      title: Text(snapshot.data!),
                    );
                  } else {
                    return const CircularProgressIndicator();
                  }
                },
              ),
            ),
            const Divider(),
            TextField(
              controller: _commentController,
              decoration: InputDecoration(
                labelText: localizations.addComment,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: _addComment,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _addComment(_commentController.text),
              child: FutureBuilder(
                future: _translateText(localizations.postComment),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Text(snapshot.data!);
                  } else {
                    return const CircularProgressIndicator();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}