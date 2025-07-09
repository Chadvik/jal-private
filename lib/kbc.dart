import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class KBCPage extends StatefulWidget {
  @override
  _KBCPageState createState() => _KBCPageState();
}

class _KBCPageState extends State<KBCPage> {
  int _score = 0;
  int _currentQuestionIndex = 0;
  String _selectedOption = '';
  bool _isAnswerSelected = false;
  bool _isAnswerCorrect = false;
  List<Map<String, dynamic>> _questions = [];
  Map<String, dynamic>? _currentQuestion;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      QuerySnapshot questionSnapshot =
      await FirebaseFirestore.instance.collection('kbcgame').get();

      if (questionSnapshot.docs.isNotEmpty) {
        setState(() {
          _questions = questionSnapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList();
          _currentQuestion = _questions[_currentQuestionIndex];
        });
      } else {
        // Handle the case where there are no questions in the collection.
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)?.noQuestionsFound ?? 'Error'),
            content: Text(AppLocalizations.of(context)?.noQuestionsFound ?? 'No questions found in the database.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context)?.ok ?? 'OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      print('Error loading questions: $e');
    }
  }

  void _checkAnswer(String selectedOption) {
    setState(() {
      _selectedOption = selectedOption;
      _isAnswerSelected = true;
      _isAnswerCorrect = _selectedOption == _currentQuestion!['correctOption'];

      if (_isAnswerCorrect) {
        _score += 10;
      }
    });

    // Show the result and proceed to the next question after a delay
    Future.delayed(Duration(seconds: 2), () {
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _selectedOption = '';
          _isAnswerSelected = false;
          _isAnswerCorrect = false;
          _currentQuestion = _questions[_currentQuestionIndex];
        });
      } else {
        // Game is complete
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)?.gameOver ?? 'Game Over'),
            content: Text('Your final score is $_score points!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context); // Navigate back to the previous page
                },
                child: Text(AppLocalizations.of(context)?.ok ?? 'OK'),
              ),
            ],
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentQuestion == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)?.dropSquad ?? 'DROP SQUAD'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(AppLocalizations.of(context)?.dropSquad ?? 'DROP SQUAD'),
            const Spacer(),
            Text('${AppLocalizations.of(context)?.score ?? 'Score'}: $_score'),
          ],
        ),
      ),
      body: SingleChildScrollView( // Add this wrapper to allow scrolling
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (_currentQuestion!['imageURL'] != null)
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(_currentQuestion!['imageURL']),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                _currentQuestion!['question'],
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  '"${_currentQuestion!['quote']}"',
                  style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.normal,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ...['option1', 'option2', 'option3', 'option4'].map((optionKey) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: InkWell(
                    onTap: !_isAnswerSelected ? () => _checkAnswer(optionKey) : null,
                    child: Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _isAnswerSelected
                              ? (_isAnswerCorrect && _selectedOption == optionKey
                              ? Colors.green
                              : (_selectedOption == optionKey
                              ? Colors.red
                              : Colors.grey))
                              : Colors.grey,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _currentQuestion![optionKey],
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                );
              }).toList(),
              if (_isAnswerSelected)
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    _isAnswerCorrect
                        ? AppLocalizations.of(context)?.correct ?? 'Correct!'
                        : AppLocalizations.of(context)?.incorrect ?? 'Incorrect!',
                    style: TextStyle(
                      color: _isAnswerCorrect ? Colors.green : Colors.red,
                      fontSize: 18,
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
}

