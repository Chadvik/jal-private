import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ContactUsPage(),
    );
  }
}

class ContactUsPage extends StatefulWidget {
  const ContactUsPage({super.key});

  @override
  _ContactUsPageState createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final String phoneNumber = '+919201910701'; // Replace with your phone number
  final String whatsappNumber = '+919201910701'; // Replace with your WhatsApp number
  final String message = 'Hi, I need some help'; // Pre-filled WhatsApp message

  // Method to open WhatsApp
  void _openWhatsApp() async {
    String androidUrl =
        "whatsapp://send?phone=$whatsappNumber&text=${Uri.encodeComponent(message)}";
    String iosUrl =
        "https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(message)}";

    try {
      if (Platform.isIOS) {
        if (await canLaunchUrl(Uri.parse(iosUrl))) {
          await launchUrl(Uri.parse(iosUrl), mode: LaunchMode.externalApplication);
        } else {
          _showError("Unable to open WhatsApp.");
        }
      } else {
        if (await canLaunchUrl(Uri.parse(androidUrl))) {
          await launchUrl(Uri.parse(androidUrl), mode: LaunchMode.externalApplication);
        } else {
          _showError("Unable to open WhatsApp.");
        }
      }
    } catch (e) {
      _showError("An error occurred: $e");
    }
  }

  // Method to make a phone call
  void _makePhoneCall() async {
    final String telUrl = "tel:$phoneNumber";

    try {
      final Uri url = Uri.parse(telUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        _showError("No app available to handle phone calls.");
      }
    } catch (e) {
      _showError("An error occurred: $e");
    }
  }

  // Method to display error messages
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Us'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _openWhatsApp,
              child: const Column(
                children: [
                  Icon(
                    FontAwesomeIcons.whatsapp,
                    size: 50,
                    color: Colors.green,
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Reach Us on WhatsApp",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),
            GestureDetector(
              onTap: _makePhoneCall,
              child: const Column(
                children: [
                  Icon(
                    Icons.call,
                    size: 50,
                    color: Colors.blue,
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Call Us",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
