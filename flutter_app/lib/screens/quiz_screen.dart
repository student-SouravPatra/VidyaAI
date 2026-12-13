import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:flutter_animate/flutter_animate.dart";

import "../services/api_service.dart";

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  Map<String, dynamic>? _question;
  String? _selectedAnswer;
  Map<String, dynamic>? _result;
  bool _loading = true;
  bool _showHint = false;
  int _startTime = 0;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    _loadQuestion();
  }

  void _loadQuestion() async {
    setState(() {
      _loading = true;
      _selectedAnswer = null;
      _result = null;
      _showHint = false;
    });
    final s = context.read<StudentProvider>();
    final q = await ApiService.getNextQuestion(
      s.currentConcept,
      s.currentMastery,
      s.studentClass,
      "math",
    );
    if (!mounted) return;
    setState(() {
      _question = q?["id"] == null ? null : q;
      _loading = false;
      _startTime = DateTime.now().millisecondsSinceEpoch;
    });
  }

  void _submitAnswer(String answer) async {
    if (_selectedAnswer != null) return;
    setState(() => _selectedAnswer = answer);
    final s = context.read<StudentProvider>();
    final elapsed =
        (DateTime.now().millisecondsSinceEpoch - _startTime) ~/ 1000;
    final result = await ApiService.submitAnswer(
      s.studentId!,
      _question!["id"],
      answer,
      elapsed,
      _showHint,
    );
    if (!mounted) return;
    if (result == null) {
      setState(() => _selectedAnswer = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not save your answer. Try again.")),
      );
      return;
    }
    s.updateMastery(result["new_mastery"]);
    _streak = result["is_correct"] == true ? _streak + 1 : 0;
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A2A3A),
        title: const Text("Quiz", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_streak > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Text("🔥", style: TextStyle(fontSize: 20)),
                  Text(
                    "$_streak",
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _question == null
          ? const Center(
              child: Text(
                "No questions available",
                style: TextStyle(color: Colors.white),
              ),
            )
          : _buildQuizBody(),
    );
  }

  Widget _buildQuizBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _masteryIndicator(),
          const SizedBox(height: 20),
          _questionCard(),
          const SizedBox(height: 20),
          ..._buildOptions(),
          const SizedBox(height: 16),
          if (_showHint && _question!["hint"] != "") _hintCard(),
          if (_result != null) _resultCard(),
          const SizedBox(height: 16),
          _actionButtons(),
        ],
      ),
    );
  }

  Widget _masteryIndicator() {
    final m = context.watch<StudentProvider>().currentMastery;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2A3A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Text("Mastery: ", style: TextStyle(color: Colors.white70)),
          Expanded(
            child: LinearProgressIndicator(
              value: m,
              minHeight: 10,
              backgroundColor: const Color(0xFF2A3A4A),
              color: m > 0.85
                  ? const Color(0xFF34A853)
                  : m > 0.6
                  ? const Color(0xFF1A73E8)
                  : const Color(0xFFEA4335),
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "${(m * 100).toInt()}%",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _questionCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFF1A2A3A),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1A73E8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Difficulty: ${_question!['difficulty']}/5",
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF34A853),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _question!["bloom_level"] ?? "",
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _question!["question"] ?? "",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  ).animate().fadeIn();

  List<Widget> _buildOptions() {
    final opts = _question!["options"] as Map<String, dynamic>? ?? {};
    return opts.entries.map((e) {
      final isSelected = _selectedAnswer == e.key;
      final isCorrect = _result?["correct_answer"] == e.key;
      Color bg = const Color(0xFF1A2A3A);
      if (_result != null) {
        if (isCorrect)
          bg = const Color(0xFF1B5E20);
        else if (isSelected && !isCorrect)
          bg = const Color(0xFFB71C1C);
      } else if (isSelected)
        bg = const Color(0xFF1A3A6A);
      return GestureDetector(
        onTap: () => _submitAnswer(e.key),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.white38 : Colors.transparent,
            ),
          ),
          child: Text(
            "${e.key.toUpperCase()}. ${e.value}",
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ).animate().slideX(begin: 0.1),
      );
    }).toList();
  }

  Widget _hintCard() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFF2A2A0A),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.yellow.shade700),
    ),
    child: Row(
      children: [
        const Icon(Icons.lightbulb, color: Colors.yellow),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            "Hint: ${_question!['hint']}",
            style: const TextStyle(color: Colors.yellow, fontSize: 14),
          ),
        ),
      ],
    ),
  );

  Widget _resultCard() {
    final correct = _result!["is_correct"] == true;
    final action = _result!["next_action"] as Map? ?? {};
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: correct ? const Color(0xFF0A2A0A) : const Color(0xFF2A0A0A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            correct ? "✅ Correct! Well done!" : "❌ Wrong! Keep trying!",
            style: TextStyle(
              color: correct
                  ? const Color(0xFF34A853)
                  : const Color(0xFFEA4335),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Mastery: ${(_result!['old_mastery'] * 100).toInt()}% → "
            "${(_result!['new_mastery'] * 100).toInt()}%",
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            action["message"] ?? "",
            style: const TextStyle(color: Color(0xFFBBDEFB)),
          ),
        ],
      ),
    ).animate().scale();
  }

  Widget _actionButtons() => Row(
    children: [
      if (_selectedAnswer == null && !_showHint)
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _showHint = true),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.yellow,
              side: const BorderSide(color: Colors.yellow),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.lightbulb_outline),
            label: const Text("Show Hint"),
          ),
        ),
      if (_result != null) ...[
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _loadQuestion,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A73E8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            label: const Text(
              "Next Question",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    ],
  );
}
