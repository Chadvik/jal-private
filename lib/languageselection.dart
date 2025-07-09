import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // For localization
import 'package:flutter_tts/flutter_tts.dart'; // Import the flutter_tts package

class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  _LanguageSelectionPageState createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  String _selectedLanguage = 'en'; // Default language (English)
  FlutterTts flutterTts = FlutterTts(); // Initialize FlutterTts
  bool isSpeaking = false;
  bool isPaused = false;

  // Function to save the selected language to Firestore
  Future<void> _saveLanguageToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'language': _selectedLanguage, // Storing selected language in Firestore
      }).catchError((e) {
        // Handle any errors if necessary
        print("Error saving language: $e");
      });
    }
  }

  // Function to read aloud the content (in this case, the language options)
  Future<void> _readAloudContent() async {
    String content = "Select a language: Hindi, Telugu, English, Tamil, Kannada.";

    // Set the TTS language based on selected language
    await flutterTts.setLanguage(_selectedLanguage == 'hi' ? 'hi-IN' : _selectedLanguage == 'te' ? 'te-IN' : 'en-US');

    if (content.isNotEmpty) {
      setState(() {
        isSpeaking = true;
      });
      await flutterTts.setSpeechRate(0.5);
      await flutterTts.speak(content);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No content available to read aloud.")),
      );
    }
  }

  // Function to pause reading
  Future<void> _pauseReading() async {
    await flutterTts.pause();
    setState(() {
      isPaused = true;
      isSpeaking = false;
    });
  }

  // Function to resume reading
  Future<void> _resumeReading() async {
    await flutterTts.speak("Resuming...");
    setState(() {
      isPaused = false;
      isSpeaking = true;
    });
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  // Build the language selection page with TTS controls
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // App Logo
            Center(
              child: Column(
                children: [
                  Image.asset(
                    'assets/logo.png', // Replace with your logo asset
                    height: 100,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome to BigHaat',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppLocalizations.of(context)!.selectLanguage,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Language Options
            Expanded(
              child: ListView(
                children: [
                  _buildLanguageOption('hi', 'हिन्दी'),
                  _buildLanguageOption('te', 'తెలుగు'),
                  _buildLanguageOption('en', 'English'),
                  _buildLanguageOption('ta', 'தமிழ்'),
                  _buildLanguageOption('kn', 'ಕನ್ನಡ'),
                ],
              ),
            ),

            // Proceed Button
            ElevatedButton(
              onPressed: () async {
                await _saveLanguageToFirestore(); // Store selected language
                Navigator.pushReplacementNamed(
                    context, '/signup'); // Navigate to Signup page
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              ),
              child: Text(
                AppLocalizations.of(context)!.selectLanguage,
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: buildSpeechControlPopup(),
    );
  }

  // Widget to build language option
  Widget _buildLanguageOption(String code, String language) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLanguage = code;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: _selectedLanguage == code ? Colors.green[100] : Colors.white,
          border: Border.all(
            color: _selectedLanguage == code ? Colors.green : Colors.grey[300]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor:
                  _selectedLanguage == code ? Colors.green : Colors.grey[300],
              child: Text(
                language[0],
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                language,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ),
            if (_selectedLanguage == code)
              const Icon(
                Icons.check_circle,
                color: Colors.green,
              ),
          ],
        ),
      ),
    );
  }

  // Popup for speech controls (play, pause, resume, stop)
  Widget buildSpeechControlPopup() {
    return FloatingActionButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Speech Controls"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSpeaking && !isPaused)
                    ElevatedButton(
                      onPressed: _pauseReading,
                      child: const Text("Pause"),
                    ),
                  if (isPaused)
                    ElevatedButton(
                      onPressed: _resumeReading,
                      child: const Text("Resume"),
                    ),
                  if (!isSpeaking)
                    ElevatedButton(
                      onPressed: _readAloudContent,
                      child: const Text("Start Reading"),
                    ),
                  if (isSpeaking || isPaused)
                    ElevatedButton(
                      onPressed: () async {
                        await flutterTts.stop();
                        setState(() {
                          isSpeaking = false;
                          isPaused = false;
                        });
                      },
                      child: const Text("Stop"),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text("Close"),
                ),
              ],
            );
          },
        );
      },
      child: const Icon(Icons.speaker),
    );
  }
}
