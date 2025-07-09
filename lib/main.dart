import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:jal/jal_sanchay_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'home_page.dart';
import 'terms_and_conditions_page.dart';
import 'consts.dart';
import 'cropPage.dart';
import 'game_page.dart';
import 'save_the_drop_game.dart';
import 'kbc.dart';
import 'rainwater_game.dart';
import 'my_farm_game.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background messages
  print('Background Message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // Initialize Gemini
  Gemini.init(
    apiKey: GEMINI_API_KEY, // Ensure GEMINI_API_KEY is defined in consts.dart
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}



class _MyAppState extends State<MyApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('selectedLanguage') ?? 'en'; // Default to English
    setState(() {
      _locale = Locale(languageCode);
    });
  }

 

  void _updateLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguage', locale.languageCode);
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jal Sanchay',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,
      locale: _locale,
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (_locale != null) return _locale;
        if (deviceLocale != null) {
          for (var locale in supportedLocales) {
            if (locale.languageCode == deviceLocale.languageCode) {
              return locale;
            }
          }
        }
        return const Locale('en');
      },
      initialRoute: '/language',
      routes: {
        '/language': (context) => LanguageSelectionPage(onLocaleChange: _updateLocale),
        '/terms': (context) => const TermsAndConditionsPage(),
        '/login': (context) => const LoginPage(),
        '/crop': (context) =>  cropPage(),
        '/jalsanchay': (context) => const JalSanchayPage(),
        '/signup': (context) => FutureBuilder<String>(
          future: _getSelectedLanguage(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return const Center(child: Text("Error loading language"));
            } else {
              return SignupPage(selectedLanguage: snapshot.data ?? 'en');
            }
          },
        ),
        '/home': (context) => const HomePage(),
        '/games': (context) => const GamePage(),
        '/save_the_drop': (context) => const SaveTheDropGame(),
        '/kbc': (context) => KBCPage(),
        '/my_farm': (context) => MyFarmGame(),
        '/rainwater': (context) => RainwaterGameScreen(),
      },
    );
  }

  // Fetch selected language from SharedPreferences
  Future<String> _getSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('selectedLanguage') ?? 'en';
  }
}

class LanguageSelectionPage extends StatefulWidget {
  final Function(Locale) onLocaleChange;

  const LanguageSelectionPage({Key? key, required this.onLocaleChange}) : super(key: key);

  @override
  State<LanguageSelectionPage> createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  String? _selectedLanguage; // Null initially (no language selected)

  Future<void> _selectLanguage(BuildContext context, String languageCode) async {
    setState(() {
      _selectedLanguage = languageCode;
    });

    final locale = Locale(languageCode);
    widget.onLocaleChange(locale);
  }

  Widget _buildLanguageOption(String languageCode, String displayName, String initialLetter) {
    final bool isSelected = _selectedLanguage == languageCode;

    return GestureDetector(
      onTap: () => _selectLanguage(context, languageCode),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[100] : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[300]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
              child: Text(
                initialLetter,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                displayName,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Colors.blue,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo
              Image.asset(
                'assets/logo.png', // Replace with your logo path
                width: 500,
                height: 200,
              ),
              const SizedBox(height: 20),
              const Text(
                "Welcome to Jal Sanchay",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 10),
              const Text(
                "Select your language",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 30),

              // Language Options
              _buildLanguageOption('hi', 'हिन्दी', 'ह'),
              _buildLanguageOption('en', 'English', 'E'),

              const SizedBox(height: 30),

              // Continue Button
              ElevatedButton(
                onPressed: _selectedLanguage == null
                    ? null // Disabled if no language is selected
                    : () {
                  // Navigate to Terms and Conditions page
                  Navigator.pushReplacementNamed(context, '/terms');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedLanguage == null
                      ? Colors.grey // Grayed out if disabled
                      : Colors.blue, // Green when active
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "Continue",
                  style: TextStyle(
                    color: _selectedLanguage == null ? Colors.black45 : Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}