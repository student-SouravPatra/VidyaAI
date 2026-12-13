import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../services/api_service.dart";

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _progress;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  void _loadProgress() async {
    final id = context.read<StudentProvider>().studentId;
    if (id != null) {
      final data = await ApiService.getProgress(id);
      if (!mounted) return;
      setState(() {
        _progress = data;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final student = context.watch<StudentProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A2A3A),
        title: Text(
          "Namaste, ${student.studentName ?? "Student"} 👋",
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => Navigator.pushReplacementNamed(context, "/login"),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _statsRow(),
                  const SizedBox(height: 24),
                  _masteryChart(),
                  const SizedBox(height: 24),
                  _startLearningCard(),
                ],
              ),
            ),
    );
  }

  Widget _statsRow() {
    final acc = _progress?["accuracy"] ?? 0;
    final concepts = _progress?["concepts_studied"] ?? 0;
    final total = _progress?["total_attempts"] ?? 0;
    return Row(
      children: [
        _statCard(
          "Accuracy",
          "$acc%",
          Icons.check_circle,
          const Color(0xFF34A853),
        ),
        const SizedBox(width: 12),
        _statCard("Concepts", "$concepts", Icons.book, const Color(0xFF1A73E8)),
        const SizedBox(width: 12),
        _statCard("Attempts", "$total", Icons.quiz, const Color(0xFFFF6D00)),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2A3A),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      );

  Widget _masteryChart() {
    final map = (_progress?["mastery_map"] as List?) ?? [];
    if (map.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2A3A),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Concept Mastery Map",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...map.map(
            (m) => _masteryBar(
              m["concept"] ?? "",
              (m["mastery"] as num).toDouble(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _masteryBar(String concept, double mastery) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          concept,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: mastery,
          backgroundColor: const Color(0xFF2A3A4A),
          color: mastery > 0.85
              ? const Color(0xFF34A853)
              : mastery > 0.6
              ? const Color(0xFF1A73E8)
              : const Color(0xFFEA4335),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        Text(
          "${(mastery * 100).toInt()}% mastered",
          style: const TextStyle(color: Colors.grey, fontSize: 11),
        ),
      ],
    ),
  );

  Widget _startLearningCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF1A73E8), Color(0xFF0D47A1)],
      ),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Ready to Learn?",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          "Practice questions at your current mastery level.",
          style: TextStyle(color: Color(0xFFBBDEFB), fontSize: 14),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () async {
            await Navigator.pushNamed(context, "/quiz");
            if (mounted) _loadProgress();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.play_arrow, color: Color(0xFF1A73E8)),
          label: const Text(
            "Start Quiz",
            style: TextStyle(
              color: Color(0xFF1A73E8),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ],
    ),
  );
}
