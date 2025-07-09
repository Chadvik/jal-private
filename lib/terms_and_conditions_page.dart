import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import 'signup_page.dart'; // Import SignupPage to navigate after accepting
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TermsAndConditionsPage extends StatefulWidget {
  const TermsAndConditionsPage({super.key});

  @override
  _TermsAndConditionsPageState createState() => _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends State<TermsAndConditionsPage> {
  bool _isChecked = false; // Tracks if the checkbox is ticked
  String? _imageUrl; // URL for the terms image
  bool _isLoading = true; // Tracks if the image is loading

  @override
  void initState() {
    super.initState();
    _fetchImageUrl();
  }

  // Fetch the image URL from Firestore
  Future<void> _fetchImageUrl() async {
    try {
      final doc =
      await FirebaseFirestore.instance.collection('jal').doc('terms').get();
      setState(() {
        _imageUrl = doc['imageURL']; // Replace 'imageURL' with your field name
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Handle the error gracefully
      print('Error fetching image URL: $e');
    }
  }

  // Save the user's acceptance of terms
  Future<void> _acceptTerms() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasAcceptedTerms', true);

    // Retrieve the selected language
    final languageCode = prefs.getString('selectedLanguage') ?? 'en'; // Default to English

    // Navigate to the Signup page and pass selected language
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => SignupPage(selectedLanguage: languageCode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Access the localization instance
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white, // Ensure the background is always white
      body: Padding(
        padding: const EdgeInsets.all(50.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_imageUrl != null)
              SizedBox(
                width: MediaQuery.of(context).size.width, // Full width
                height: MediaQuery.of(context).size.width *
                    (599 / 1639), // Aspect ratio
                child: Image.network(
                  _imageUrl!,
                  fit: BoxFit.contain, // Ensure the image fits well
                ),
              )
            else
              Text(
                localizations.imageLoadError,
                style: const TextStyle(color: Colors.black87), // Vivid text color
              ),
            const SizedBox(height: 20),

            // Terms and Conditions Content
            Text(
              localizations.welcomeTitle,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87, // Vivid text color
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              localizations.reviewAndAccept,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87, // Vivid text color
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Example Terms Text (replace with your actual terms)
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  localizations.termsContent,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87, // Vivid text color
                  ),
                  textAlign: TextAlign.justify,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Terms Checkbox
            Row(
              children: [
                Checkbox(
                  value: _isChecked,
                  onChanged: (value) {
                    setState(() {
                      _isChecked = value ?? false;
                    });
                  },
                ),
                Expanded(
                  child: Text(
                    localizations.agreeToTerms,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87, // Vivid text color
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Continue Button
            ElevatedButton(
              onPressed: _isChecked
                  ? () {
                _acceptTerms();
              }
                  : null, // Disable if not checked
              style: ElevatedButton.styleFrom(
                backgroundColor: _isChecked ? Colors.blue : Colors.grey,
              ),
              child: Text(
                localizations.continueButton,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
