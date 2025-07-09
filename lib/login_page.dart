import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _isEmailLogin = false;
  bool _isPhoneLogin = false;

  String? _verificationId;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _loadSavedLocale();

    // Redirect to jalsanchayPage if user is already authenticated
    if (_auth.currentUser != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/jalsanchay');
      });
    }
  }

  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('selectedLanguage') ?? 'en'; // Default to English
    setState(() {
      _locale = Locale(languageCode);
    });
  }

  Future<void> _updateUserLanguage(String languageCode) async {
    final user = _auth.currentUser;
    if (user != null) {
      // Update language in Firestore
      FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'language': languageCode,
      }).catchError((e) {
        _showError("Failed to update language: $e");
      });
    }
  }

  Future<void> _loginWithEmail() async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // After successful login, update the user's language
      String selectedLanguage = _locale?.languageCode ?? 'en';  // Get selected language code
      await _updateUserLanguage(selectedLanguage);

      Navigator.pushReplacementNamed(context, '/jalsanchay');
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _loginWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth?.accessToken,
        idToken: googleAuth?.idToken,
      );

      await _auth.signInWithCredential(credential);

      // After successful login, update the user's language
      String selectedLanguage = _locale?.languageCode ?? 'en';  // Get selected language code
      await _updateUserLanguage(selectedLanguage);

      Navigator.pushReplacementNamed(context, '/jalsanchay');
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _loginWithPhone() async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: _phoneController.text.trim(),
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          Navigator.pushReplacementNamed(context, '/jalsanchay');
        },
        verificationFailed: (FirebaseAuthException e) {
          _showError(e.message!);
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _verificationId = verificationId;
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _verifyOtp() async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: _otpController.text.trim(),
      );

      await _auth.signInWithCredential(credential);
      Navigator.pushReplacementNamed(context, '/jalsanchay');
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $message')),
    );
  }

  void _changeLanguage(String languageCode) async {
    // Store in SharedPreferences (for local app settings)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguage', languageCode);

    // Update Firebase with new language preference
    await _updateUserLanguage(languageCode);

    // Update the app's locale
    setState(() {
      _locale = Locale(languageCode);
    });
  }
  void _loginUser() async {
  // Perform login logic here

  // If login is successful, save login state
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isLoggedIn', true);

  // Navigate to the jalsanchay page
  Navigator.pushReplacementNamed(context, '/jalsanchay');
}
void _logoutUser() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('isLoggedIn'); // Clear the login state

  // Navigate back to the login page
  Navigator.pushReplacementNamed(context, '/login');
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: ListView(
            shrinkWrap: true,
            children: [
              const SizedBox(height: 40),
              Image.asset(
                'assets/logo.png',
                height: 100,
              ),
              const SizedBox(height: 30),
              if (_isEmailLogin)
                Column(
                  children: [
                    _buildTextField(
                      controller: _emailController,
                      labelText: 'Email',
                      icon: Icons.email,
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      controller: _passwordController,
                      labelText: 'Password',
                      icon: Icons.lock,
                      obscureText: true,
                    ),
                    const SizedBox(height: 20),
                    _buildHighlightedButton('Login', _loginWithEmail),
                    const SizedBox(height: 20),
                    _buildBackButton(),
                  ],
                )
              else if (_isPhoneLogin)
                Column(
                  children: [
                    _buildTextField(
                      controller: _phoneController,
                      labelText: 'Phone Number',
                      icon: Icons.phone,
                    ),
                    const SizedBox(height: 20),
                    _buildHighlightedButton('Send OTP', _loginWithPhone),
                    if (_verificationId != null) ...[
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: _otpController,
                        labelText: 'Enter OTP',
                        icon: Icons.sms,
                      ),
                      const SizedBox(height: 20),
                      _buildHighlightedButton('Verify OTP', _verifyOtp),
                    ],
                    const SizedBox(height: 20),
                    _buildBackButton(),
                  ],
                )
              else
                Column(
                  children: [
                    _buildIconButton(
                      icon: Icons.email,
                      text: 'Email Login',
                      onPressed: () {
                        setState(() {
                          _isEmailLogin = true;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildIconButton(
                      icon: Icons.g_mobiledata,
                      text: 'Google Login',
                      onPressed: _loginWithGoogle,
                    ),
                    const SizedBox(height: 20),
                    _buildIconButton(
                      icon: Icons.phone,
                      text: 'Phone Login',
                      onPressed: () {
                        setState(() {
                          _isPhoneLogin = true;
                        });
                      },
                    ),
                  ],
                ),
              const SizedBox(height: 30),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/signup');
                  },
                  child: const Text(
                    "Don't have an account? Sign up",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Colors.grey.shade200,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
      obscureText: obscureText,
    );
  }

  Widget _buildHighlightedButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      child: Text(text),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String text,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        backgroundColor: Colors.grey.shade100,
        foregroundColor: Colors.blue,
        elevation: 0,
      ),
      icon: Icon(icon),
      label: Text(text),
    );
  }

  Widget _buildBackButton() {
    return TextButton(
      onPressed: () {
        setState(() {
          _isEmailLogin = false;
          _isPhoneLogin = false;
        });
      },
      child: const Text(
        'Back to login',
        style: TextStyle(color: Colors.blue),
      ),
    );
  }
}
