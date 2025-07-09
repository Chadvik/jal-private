import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

class FeedbackPage extends StatefulWidget {
  @override
  _FeedbackPageState createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _feedbackController = TextEditingController();
  bool _isSubmitting = false;
  String _selectedRating = '';
  String? _backgroundImageUrl;

  final List<String> _acknowledgmentEmojis = [
    '💧',
    '🌱',
    '🍀',
  ];

  @override
  void initState() {
    super.initState();
    _setLocalBackgroundImage();
  }

  void _setLocalBackgroundImage() {
    setState(() {
      _backgroundImageUrl = 'assets/image.png'; // Path to your local asset
    });
  }

  Future<void> _submitFeedback() async {
    if (_formKey.currentState!.validate() && _selectedRating.isNotEmpty) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await FirebaseFirestore.instance.collection('feedback').add({
            'email': user.email,
            'feedback': _feedbackController.text.trim(),
            'rating': _selectedRating,
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Feedback submitted successfully!')),
          );

          _feedbackController.clear();
          setState(() {
            _selectedRating = '';
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User not logged in')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide feedback and a rating.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback'),
        backgroundColor: isDarkMode ? Colors.black : Colors.blue,
      ),
      body: _backgroundImageUrl == null
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    child: Image.asset(
                      _backgroundImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Text('Failed to load background image'),
                        );
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'We value your feedback! Let us know your thoughts.',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _feedbackController,
                                decoration: InputDecoration(
                                  labelText: 'Your Feedback',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(
                                    Icons.feedback,
                                    color: isDarkMode
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                                maxLines: 5,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Feedback cannot be empty';
                                  }
                                  return null;
                                },
                                style: TextStyle(
                                  color:
                                      isDarkMode ? Colors.white : Colors.black,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'How would you rate our app:',
                                style: TextStyle(
                                  fontSize: 16,
                                  color:
                                      isDarkMode ? Colors.white : Colors.black,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _selectedRating = 'Excellent 🌟';
                                    }),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.star,
                                          size: 40,
                                          color:
                                              _selectedRating == 'Excellent 🌟'
                                                  ? Colors.yellow
                                                  : (isDarkMode
                                                      ? Colors.grey[400]
                                                      : Colors.grey),
                                        ),
                                        const Text('Excellent'),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _selectedRating = 'Happy 😊';
                                    }),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.sentiment_satisfied,
                                          size: 40,
                                          color: _selectedRating == 'Happy 😊'
                                              ? Colors.green
                                              : (isDarkMode
                                                  ? Colors.grey[400]
                                                  : Colors.grey),
                                        ),
                                        const Text('Happy'),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _selectedRating = 'Okish 👍🏻';
                                    }),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.thumbs_up_down,
                                          size: 40,
                                          color: _selectedRating == 'Okish 👍🏻'
                                              ? Colors.orange
                                              : (isDarkMode
                                                  ? Colors.grey[400]
                                                  : Colors.grey),
                                        ),
                                        const Text('Okish'),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _selectedRating = 'Bad 😕';
                                    }),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.sentiment_dissatisfied,
                                          size: 40,
                                          color: _selectedRating == 'Bad 😕'
                                              ? Colors.red
                                              : (isDarkMode
                                                  ? Colors.grey[400]
                                                  : Colors.grey),
                                        ),
                                        const Text('Bad'),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _selectedRating = 'Very Bad 😢';
                                    }),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.sentiment_very_dissatisfied,
                                          size: 40,
                                          color:
                                              _selectedRating == 'Very Bad 😢'
                                                  ? Colors.purple
                                                  : (isDarkMode
                                                      ? Colors.grey[400]
                                                      : Colors.grey),
                                        ),
                                        const Text('Very Bad'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed:
                                    _isSubmitting ? null : _submitFeedback,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDarkMode
                                      ? Colors.grey[800]
                                      : Colors.blue,
                                ),
                                child: _isSubmitting
                                    ? const CircularProgressIndicator()
                                    : const Text('Submit'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'User Feedback:',
                          style: TextStyle(
                            fontSize: 18,

                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('feedback')
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }
                            final feedbackDocs = snapshot.data!.docs;
                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: feedbackDocs.length,
                              itemBuilder: (context, index) {
                                final feedback = feedbackDocs[index];
                                final feedbackText = feedback['feedback'] ?? '';
                                final feedbackRating = feedback['rating'] ?? '';
                                final emoji = _acknowledgmentEmojis[Random()
                                    .nextInt(_acknowledgmentEmojis.length)];
                                return ListTile(
                                  title: Text(
                                    feedbackText,
                                    style: TextStyle(
                                      color: isDarkMode
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                  subtitle: Text(
                                    feedbackRating + ' ' + emoji,
                                    style: TextStyle(
                                      color: isDarkMode
                                          ? Colors.white70
                                          : Colors.black87,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}