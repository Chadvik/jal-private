import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dash_chat_2/dash_chat_2.dart'; // Chat UI
import 'package:flutter_gemini/flutter_gemini.dart'; // Gemini chatbot integration
import 'package:jal/feedback_page.dart';
import 'package:jal/homepage1.dart';
import 'game_page.dart';
import 'rewards_page.dart';
import 'package:jal/water_reuse.dart';
import 'post_screen.dart';
import 'reels_page.dart';
import 'community_page.dart';
import 'signup_page.dart';
import 'search_page.dart';
import 'home_content_detail_page.dart';
import 'profile_page.dart';
import 'contact_us_page.dart';
import 'about_us_page.dart';
import 'leaderboard_page.dart';
import 'map_screen.dart';
import 'pages/weather_page.dart';
import 'video_player_page.dart';
import 'package:translator/translator.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isDarkMode = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? userId; // Add userId property

  // Animation controller for the chatbot
  late AnimationController _controller;
  late Animation<double> _jumpAnimation;

  // Chatbot setup
  final Gemini gemini = Gemini.instance;
  List<ChatMessage> messages = []; 
  final ChatUser currentUser = ChatUser(id: "0", firstName: "User");
  final ChatUser botUser = ChatUser(
    id: "1",
    firstName: "Chat Bot",
    profileImage: "https://cdn-icons-png.flaticon.com/128/8943/8943377.png",
  );

  final List<Widget> _screens = [
    HomeScreen(),
    ReelsPage(),
    const SizedBox.shrink(), // Placeholder for post hovering
    CommunityPage(),
    WeatherPage() // Placeholder for Weather
  ];

  @override
  void initState() {
    super.initState();

    // Initialize userId
    final user = _auth.currentUser;
    if (user != null) {
      userId = user.uid;
    }

    // Initialize the animation controller
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);

    _jumpAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  Future<String> translateText(String text, String languageCode) async {
    final translator = GoogleTranslator();
    final translation = await translator.translate(text, from: 'en', to: languageCode);
    return translation.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onBottomNavTapped(int index) {
    if (index == 2) {
      // Show hovering options for posting
      showModalBottomSheet(
        context: context,
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.forum, color: Color(0xFF1E90FF)),
              title: Text(AppLocalizations.of(context)!.postInCommunity),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const PostScreen(collection: 'community_posts'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.video_call, color: Color(0xFF1E90FF)),
              title: Text(AppLocalizations.of(context)!.postInReels),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PostScreen(collection: 'reels'),
                  ),
                );
              },
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close the dialog
            },
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              // Retrieve selected language from SharedPreferences
              final prefs = await SharedPreferences.getInstance();
              final selectedLanguage = prefs.getString('selectedLanguage') ?? 'en'; // Default to 'en' if not set

              await _auth.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => SignupPage(selectedLanguage: selectedLanguage), // Pass the selected language
                ),
                    (route) => false, // Remove all previous routes
              );
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  // Chatbot modal
  void _openChatBot() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: DashChat(
            currentUser: currentUser,
            onSend: _handleMessage,
            messages: messages,
          ),
        ),
      ),
    );
  }

  // Handle sending messages
  void _handleMessage(ChatMessage chatMessage) {
    setState(() {
      messages.insert(0, chatMessage);
    });

    try {
      String question = chatMessage.text;
      gemini.streamGenerateContent(question).listen((response) {
        setState(() {
          messages.insert(
            0,
            ChatMessage(
              user: botUser,
              text: response.content?.parts
                  ?.map((part) => part.text)
                  .join(' ') ??
                  '',
              createdAt: DateTime.now(),
            ),
          );
        });
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text(
              'Jal Sanchay',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Color(0xFF1E90FF), // Use Dodger Blue
            actions: [
              IconButton(
                icon: Icon(Icons.search),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SearchPage()),
                  );
                },
                
              ),
              IconButton(
                icon: Icon(Icons.water_drop),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => WaterReusePage()),
                  );
                },
              ),
            ],
          ),
          drawer: Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                FutureBuilder(
                  future: FirebaseFirestore.instance
                      .collection('users') // Fetch from the users collection
                      .doc(userId) // Replace userId with the logged-in user's ID
                      .get(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return UserAccountsDrawerHeader(
                        decoration: BoxDecoration(
                          color: Color(0xFF1E90FF), // Dodger Blue
                        ),
                        accountName: CircularProgressIndicator(color: Colors.white),
                        accountEmail: null,
                        currentAccountPicture: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person,
                              color: Color(0xFF1E90FF), size: 40),
                        ),
                      );
                    }
                    if (!snapshot.hasData || snapshot.data == null) {
                      return UserAccountsDrawerHeader(
                        decoration: BoxDecoration(
                          color: Color(0xFF1E90FF), // Dodger Blue
                        ),
                        accountName: Text(
                          'Hi! Guest',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        accountEmail: null,
                        currentAccountPicture: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person,
                              color: Color(0xFF1E90FF), size: 40),
                        ),
                      );
                    }

                    final userData = snapshot.data!.data() as Map<String, dynamic>;
                    return UserAccountsDrawerHeader(
                      decoration: BoxDecoration(
                        color: Color(0xFF1E90FF), // Dodger Blue
                      ),
                      accountName: Text(
                        '${userData['first_name']} ${userData['last_name']}',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      accountEmail: Text(
                        userData['email'] ?? '',
                        style: TextStyle(color: Colors.white),
                      ),
                      currentAccountPicture: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person,
                            color: Color(0xFF1E90FF), size: 40),
                      ),
                    );
                  },
                ),
          ListTile(
            leading: const Icon(Icons.person, color: Color(0xFF1E90FF)),
            title: Text(AppLocalizations.of(context)!.userSettings),
            onTap: () {
              if (userId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(userId: userId!),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.userNotLoggedIn)),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.message, color: Color(0xFF1E90FF)),
            title: Text(AppLocalizations.of(context)!.leaderboard),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LeaderboardPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.message, color: Color(0xFF1E90FF)),
            title: Text(AppLocalizations.of(context)!.rewards),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RewardsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.message, color: Color(0xFF1E90FF)),
            title: Text(AppLocalizations.of(context)!.games),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => GamePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.message, color: Color(0xFF1E90FF)),
            title: Text(AppLocalizations.of(context)!.contactUs),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ContactUsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.message, color: Color(0xFF1E90FF)),
            title: Text(AppLocalizations.of(context)!.feedback),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => FeedbackPage()),
              );
            },
          ),
        
          ListTile(
            leading: const Icon(Icons.message, color: Color(0xFF1E90FF)),
            title: Text(AppLocalizations.of(context)!.aboutUs),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AboutAppPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Color(0xFF1E90FF)),
            title: Text(AppLocalizations.of(context)!.logout),
            onTap: _logout,
          ),
              ],
            ),
          ),
          body: _screens[_currentIndex],
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _onBottomNavTapped,
              selectedItemColor: const Color(0xFF1E90FF),
              unselectedItemColor: Colors.grey,
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home),
                  label: AppLocalizations.of(context)!.home,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.play_circle_outline),
                  label: AppLocalizations.of(context)!.reels,
                ),
                BottomNavigationBarItem(
                  icon: const CircleAvatar(
                    radius: 12,
                    backgroundColor: Color(0xFF1E90FF),
                    child: Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                  label: AppLocalizations.of(context)!.post,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.forum),
                  label: AppLocalizations.of(context)!.community,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.cloud),
                  label: AppLocalizations.of(context)!.weather,
                ),
              ],
            ),
        ),


        if(_currentIndex ==0)
          Positioned(
            right: 20,  // Moves the icon to the right
            bottom: 100,  // Adjust the bottom position as needed
            child: GestureDetector(
              onTap: _openChatBot,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end, // Align text to the right
                children: [
                  ClipOval(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      color: Colors.blue, // Background color for the circle
                      child: Image.asset(
                        'assets/water_wave.gif',
                        height: 50, // Adjust size as needed
                        width: 50,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'How can I assist you?',
                    style: TextStyle(
                      color: Colors.black, // Adjust text color
                      fontWeight: FontWeight.normal, // Lighter font weight
                      fontSize: 12,  // Smaller font size
                    ),
                  ),
                ],
              ),
            ),
          ),
        if(_currentIndex==0)
          Positioned(
            top: MediaQuery.of(context).size.height / 1.8 - 50,
            right: 0,
            child: WigglingPopupButton(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VideoPlayerPage(),
                  ),
                );
              },
            ),
          ),

      ],
    );
  }
}
class WigglingPopupButton extends StatefulWidget {
  final VoidCallback onTap;

  const WigglingPopupButton({required this.onTap, Key? key}) : super(key: key);

  @override
  _WigglingPopupButtonState createState() => _WigglingPopupButtonState();
}

class _WigglingPopupButtonState extends State<WigglingPopupButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 5 * _controller.value),
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              width: 50,
              height: 80,
              decoration: const BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  bottomLeft: Radius.circular(50),
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.music_video_sharp,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


class HomeScreen extends StatefulWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = "All";
  final GoogleTranslator translator = GoogleTranslator();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ScrollController _scrollController = ScrollController();
  String userLanguage = "en"; // Default language
  final FlutterTts flutterTts = FlutterTts();
  bool isSpeaking = false;
  bool isPaused = false;

  final Map<String, double> categoryOffsets = {
    'All': 0.0,
    'Success stories': 300.0,
    'Verified research articles': 600.0,
    'Schemes': 900.0,
    'News': 1200.0,
    'Water saving techniques': 1500.0,
  };

  Widget _buildWaterCalculationCard() {
  return GestureDetector(
    onTap: () {
      // Navigate to the Groundwater Resources Page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Homepage1()),
      );
    },
    child: Card(
      elevation: 5.0,
      color: Colors.orange[400],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Container(
        height: 120.0,
        width: 150.0,
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.water, color: Colors.white, size: 30.0),
            const SizedBox(width: 10.0),
            Expanded(
              child: Text(
                "Water Calculation Tool",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
Widget _buildGroundwaterResourcesCard() {
  return GestureDetector(
    onTap: () {
      // Navigate to the Groundwater Resources Page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MapScreen()),
      );
    },
    child: Card(
      elevation: 5.0,
      color: Colors.teal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Container(
        height: 120.0,
        width: 150.0,
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.water, color: Colors.white, size: 30.0),
            const SizedBox(width: 10.0),
            Expanded(
              child: Text(
                "Groundwater Resources",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}




  Future<void> _fetchAndSetUserLanguage() async {
    try {
      String uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (uid.isNotEmpty) {
        DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
        if (userDoc.exists) {
          userLanguage = userDoc['language'] ?? "en";
          print('User Language: $userLanguage');
        } else {
          print('User document not found');
        }
      } else {
        print('User not logged in');
      }
    } catch (e) {
      print('Error fetching user language: $e');
    }
  }

  Future<void> _translateAndUpdateTitles(String category) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(category.toLowerCase())
          .orderBy('timestamp', descending: true)
          .get();

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        String title = data['title'] ?? "Untitled";
        Translation translation = await translator.translate(title, to: userLanguage);
        String translatedTitle = translation.text;

        await _firestore.collection(category.toLowerCase()).doc(doc.id).update({
          'translatedTitle': translatedTitle,
        });
      }

      setState(() {});
    } on FirebaseException catch (e) {
      print('Error fetching data: $e');
    } on Exception catch (e) {
      print('Error translating title: $e');
    } catch (e) {
      print('An error occurred: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchAndSetUserLanguage().then((_) {
      for (var category in ['Success stories', 'Verified research articles', 'Schemes', 'News', 'Water saving techniques']) {
        _translateAndUpdateTitles(category);
      }
      flutterTts.setCompletionHandler(() {
        setState(() {
          isSpeaking = false;
          isPaused = false;
        });
      });
    });
  }

  void _scrollToCategory(String category) {
    setState(() {
      selectedCategory = category;
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        categoryOffsets[category]!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _openDetailPage(BuildContext context, String contentId, String collection) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HomeContentDetail(
          contentId: contentId,
          collection: collection,
        ),
      ),
    );
  }

  Future<void> _readAloudContent() async {
    String content = "";

    final topStoriesSnapshot = await widget._firestore
        .collection('top_stories')
        .orderBy('timestamp', descending: true)
        .limit(5)
        .get();

    if (topStoriesSnapshot.docs.isNotEmpty) {
      content += "Top Stories:\n";
      for (var doc in topStoriesSnapshot.docs) {
        content += "${doc['title']}\n";
      }
    }

    for (var category in categoryOffsets.keys) {
      final collectionName = category == "All" ? "all" : category.toLowerCase();
      final categorySnapshot = await widget._firestore
          .collection(collectionName)
          .orderBy('timestamp', descending: true)
          .get();

      if (categorySnapshot.docs.isNotEmpty) {
        content += "\n$category:\n";
        for (var doc in categorySnapshot.docs) {
          content += "${doc['title']}\n";
        }
      }
    }

    if (content.isNotEmpty) {
      setState(() {
        isSpeaking = true;
      });
      await flutterTts.setLanguage("en-US");
      await flutterTts.setSpeechRate(0.5);
      await flutterTts.speak(content);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No content available to read aloud.")),
      );
    }
  }

  Future<void> _pauseReading() async {
    await flutterTts.pause();
    setState(() {
      isPaused = true;
      isSpeaking = false;
    });
  }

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

  Widget buildSpeechControlPopup() {
    return Positioned(
      top: 16.0,
      right: 16.0,
      child: FloatingActionButton(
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
      ),
    );
  }

  @override
  Widget _buildCategoryBar() {
    return Container(
      height: 50.0,
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: categoryOffsets.keys.map((category) {
          return GestureDetector(
            onTap: () => _scrollToCategory(category),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              margin: const EdgeInsets.symmetric(horizontal: 5.0),
              decoration: BoxDecoration(
                color: selectedCategory == category ? Colors.blue : Colors.grey[300],
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    color: selectedCategory == category ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Carousel Section
                StreamBuilder<QuerySnapshot>(
                  stream: widget._firestore
                      .collection('top_stories')
                      .orderBy('timestamp', descending: true)
                      .limit(5)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final topStories = snapshot.data!.docs;
                    return CarouselSlider(
                      options: CarouselOptions(
                        height: 200.0,
                        autoPlay: true,
                        enlargeCenterPage: true,
                      ),
                      items: topStories.map((article) {
                        final data = article.data() as Map<String, dynamic>;
                        return GestureDetector(
                          onTap: () {
                            _openDetailPage(context, article.id, 'top_stories');
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 5.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.0),
                              image: DecorationImage(
                                image: NetworkImage(data['imageUrl']),
                                fit: BoxFit.cover,
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: Container(
                                color: Colors.black.withOpacity(0.6),
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  data['translatedTitle'] ?? data['title'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                // Additional Services Section (Below Carousel)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Additional Services",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      SizedBox(
                    height: 180.0, // Height of the service section
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildWaterCalculationCard(), // This card will navigate to the WaterCalculationPage
                        const SizedBox(width: 16.0),
                        _buildGroundwaterResourcesCard(), // This card will navigate to the GroundwaterResourcesPage
                        const SizedBox(width: 16.0),
                        // You can add more service cards here as needed
                      ],
                  ),
                ),
                // Category Bar
                _buildCategoryBar(),
                // Categories and Content
                ...categoryOffsets.keys.map((category) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 16.0),
                        child: Text(
                          category,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 200.0,
                        child: StreamBuilder<QuerySnapshot>(
                          stream: widget._firestore
                              .collection(category == "All"
                                  ? 'all'
                                  : category.toLowerCase())
                              .orderBy('timestamp', descending: true)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }
                            final docs = snapshot.data!.docs;
                            if (docs.isEmpty) {
                              return const Center(
                                  child: Text("No news available."));
                            }
                            return ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: docs.length,
                              itemBuilder: (context, index) {
                                final article = docs[index];
                                final data =
                                    article.data() as Map<String, dynamic>;
                                return Card(
                                  margin: const EdgeInsets.all(10.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      _openDetailPage(
                                          context, article.id, category.toLowerCase());
                                    },
                                    child: SizedBox(
                                      width: 150.0,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Image.network(
                                            data['imageUrl'],
                                            height: 100.0,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              data['translatedTitle'] ?? data['title'],
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ),
          buildSpeechControlPopup(),
        ],
      ),
    )
    ],),);
      
  }
}
