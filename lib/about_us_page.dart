import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Fetch localized strings
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations?.aboutAppTitle ?? "About Jal Sanchay"),
        backgroundColor: const Color(0xFF1E90FF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo and Tagline Section
            Center(
              child: Column(
                children: [
                  Text(
                    localizations?.appName ?? 'Jal Sanchay',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E90FF),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations?.tagline ?? 'Save Water, Save Lives!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // About Us Section
            Text(
              localizations?.aboutUsTitle ?? 'About Us',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              localizations?.aboutUsContent ?? '',
              style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 20),

            // Community Guidelines Section
            Text(
              localizations?.communityGuidelinesTitle ?? 'Community Guidelines',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              localizations?.communityGuidelinesContent ?? '',
              style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            const SizedBox(height: 20),

            // Navigation Links Section
            const Divider(),
            ListTile(
              leading: const Icon(Icons.privacy_tip, color: Color(0xFF1E90FF)),
              title: Text(localizations?.privacyPolicy ?? 'Privacy Policy'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PrivacyPolicyPage()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.rule, color: Color(0xFF1E90FF)),
              title: Text(localizations?.termsAndConditions ?? 'Terms and Conditions'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TermsAndConditionsPage()),
                );
              },
            ),
            const Divider(),

            // Footer Section
            const SizedBox(height: 30),
            Center(
              child: Text(
                localizations?.footerMessage ?? 'Together, we can make a difference!\nThank you for supporting Jal Sanchay.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Privacy Policy Page
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations?.privacyPolicy ?? 'Privacy Policy'),
        backgroundColor: const Color(0xFF1E90FF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          localizations?.privacyPolicy ?? 'Privacy Policy Content Goes Here.\n\nWe ensure that your data is safe and secure.',
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
      ),
    );
  }
}

// Terms and Conditions Page
class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations?.termsAndConditions ?? 'Terms and Conditions'),
        backgroundColor: const Color(0xFF1E90FF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          localizations?.termsAndConditions ?? 'Terms and Conditions Content Goes Here.\n\nBy using this app, you agree to adhere to our community guidelines.',
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
      ),
    );
  }
}
