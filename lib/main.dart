// lib/main.dart
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(FlashQuizApp());

class FlashQuizApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Flashcards App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      home: FlashQuizHome(),
    );
  }
}

// -------------------- Flashcard Model --------------------
class Flashcard {
  final String question;
  final String answer;
  Flashcard({required this.question, required this.answer});
}

// -------------------- Home Screen --------------------
class FlashQuizHome extends StatefulWidget {
  @override
  _FlashQuizHomeState createState() => _FlashQuizHomeState();
}

class _FlashQuizHomeState extends State<FlashQuizHome> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<Flashcard> _cards = [];
  int _initialCount = 0;

  final List<Flashcard> _pool = [
    Flashcard(question: 'What is Flutter?', answer: 'A UI toolkit by Google.'),
    Flashcard(question: 'What language is used in Flutter?', answer: 'Dart.'),
    Flashcard(question: 'What is a Widget?', answer: 'Building block of UI.'),
    Flashcard(question: 'What is setState()?', answer: 'To update UI state.'),
    Flashcard(question: 'What is hot reload?', answer: 'Instant UI update without restart.'),
    Flashcard(question: 'What is MaterialApp?', answer: 'Root widget of a Flutter app.'),
    Flashcard(question: 'What is pubspec.yaml?', answer: 'Configuration and dependency file.'),
    Flashcard(question: 'What is Navigator?', answer: 'Manages navigation stack.'),
    Flashcard(question: 'What is an async function?', answer: 'Function that returns Future and uses await.'),
    Flashcard(question: 'What is Stream?', answer: 'Sequence of async events.'),
  ];

  @override
  void initState() {
    super.initState();
    _loadNewQuiz();
  }

  // -------------------- Load new quiz set --------------------
  void _loadNewQuiz() {
    final rnd = Random();
    final shuffled = List<Flashcard>.from(_pool)..shuffle(rnd);
    final newSet = shuffled.take(10).toList();

    // remove old items with animation
    for (int i = _cards.length - 1; i >= 0; i--) {
      final removed = _cards.removeAt(i);
      _listKey.currentState?.removeItem(
        i,
            (context, animation) => _buildCard(removed, i, animation),
        duration: Duration(milliseconds: 200),
      );
    }

    // insert new quiz set
    _cards = [];
    _initialCount = newSet.length;
    Future.microtask(() {
      for (var i = 0; i < newSet.length; i++) {
        _cards.insert(i, newSet[i]);
        _listKey.currentState?.insertItem(i, duration: Duration(milliseconds: 250 + i * 20));
      }
      setState(() {});
    });
  }

  int get _learnedCount => _initialCount - _cards.length;

  // -------------------- Mark flashcard as learned --------------------
  void _markLearnedAt(int index) {
    final removedCard = _cards[index];
    _cards.removeAt(index);
    _listKey.currentState?.removeItem(
      index,
          (context, animation) => _buildCard(removedCard, index, animation, removed: true),
      duration: Duration(milliseconds: 300),
    );
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Marked learned: "${removedCard.question}"')),
    );
  }

  // -------------------- Add new question dynamically --------------------
  void _addNewCard(Flashcard card) {
    _cards.insert(0, card);
    _initialCount++;
    _listKey.currentState?.insertItem(0, duration: Duration(milliseconds: 400));
    setState(() {});
  }

  final Set<Flashcard> _expandedSet = {};

  void _toggleExpand(Flashcard card) {
    setState(() {
      if (_expandedSet.contains(card)) {
        _expandedSet.remove(card);
      } else {
        _expandedSet.add(card);
      }
    });
  }

  // -------------------- Build each flashcard widget --------------------
  Widget _buildCard(Flashcard card, int index, Animation<double> animation, {bool removed = false}) {
    return SizeTransition(
      sizeFactor: animation,
      axisAlignment: 0.0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Dismissible(
            key: ValueKey(card.question + card.answer),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.check, color: Colors.white),
                  SizedBox(width: 6),
                  Text('Learned', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            onDismissed: (_) {
              final existingIndex = _cards.indexWhere(
                    (c) => c.question == card.question && c.answer == card.answer,
              );
              if (existingIndex != -1) {
                _markLearnedAt(existingIndex);
              }
            },
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              title: Text(card.question, style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: AnimatedCrossFade(
                firstChild: SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(card.answer),
                ),
                crossFadeState: _expandedSet.contains(card)
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: Duration(milliseconds: 250),
              ),
              trailing: Icon(
                _expandedSet.contains(card) ? Icons.expand_less : Icons.expand_more,
              ),
              onTap: () => _toggleExpand(card),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onRefresh() async {
    await Future.delayed(Duration(milliseconds: 300));
    _loadNewQuiz();
  }

  Future<void> _showAddDialog() async {
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Flashcard'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: qCtrl, decoration: InputDecoration(labelText: 'Question')),
            TextField(controller: aCtrl, decoration: InputDecoration(labelText: 'Answer')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final q = qCtrl.text.trim();
              final a = aCtrl.text.trim();
              if (q.isNotEmpty && a.isNotEmpty) {
                _addNewCard(Flashcard(question: q, answer: a));
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please enter both fields')),
                );
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  // -------------------- UI Build --------------------
  @override
  Widget build(BuildContext context) {
    final total = _initialCount;
    final learned = _learnedCount;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: Icon(Icons.add),
        tooltip: 'Add New Question',
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 150,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: EdgeInsets.only(left: 16, bottom: 12),
                title: Text('$learned of $total learned'),
                background: Container(
                  alignment: Alignment.bottomLeft,
                  padding: EdgeInsets.only(left: 16, bottom: 45),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Flashcards',
                          style: TextStyle(fontSize: 22, color: Colors.white)),
                      SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: total == 0 ? 0 : (learned / total),
                        minHeight: 6,
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Tap to reveal the answer. Swipe left to mark as learned.',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: true,
              child: AnimatedList(
                key: _listKey,
                initialItemCount: _cards.length,
                physics: AlwaysScrollableScrollPhysics(),
                itemBuilder: (context, index, animation) {
                  final card = _cards[index];
                  return _buildCard(card, index, animation);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
