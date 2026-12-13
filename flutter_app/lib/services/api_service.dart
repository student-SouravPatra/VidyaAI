import "dart:convert";

import "package:http/http.dart" as http;
import "package:flutter/foundation.dart";

const String BASE_URL = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8000',
);

class StudentProvider extends ChangeNotifier {
  String? studentId;
  String? studentName;
  String language = "hindi";
  int studentClass = 6;
  double currentMastery = 0.0;
  String currentConcept = "fractions_basic";

  void setStudent(Map<String, dynamic> data) {
    studentId = data["student_id"] ?? data["id"];
    studentName = data["name"];
    language = data["language"] ?? "hindi";
    studentClass = data["class"] ?? data["student_class"] ?? 6;
    currentMastery = 0.0;
    notifyListeners();
  }

  void updateMastery(double m) {
    currentMastery = m;
    notifyListeners();
  }
}

class ApiService {
  static Future<Map<String, dynamic>?> login(
    String name,
    String password,
  ) async {
    try {
      final res = await http.post(
        Uri.parse("$BASE_URL/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "password": password}),
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (e) {
      debugPrint("Login error: $e");
    }
    return null;
  }

  static Future<Map<String, dynamic>?> register(
    String name,
    String language,
    int cls,
    String pw,
  ) async {
    try {
      final res = await http.post(
        Uri.parse("$BASE_URL/students/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "language": language,
          "student_class": cls,
          "password": pw,
        }),
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (e) {
      debugPrint("Register error: $e");
    }
    return null;
  }

  static Future<Map<String, dynamic>?> getNextQuestion(
    String conceptId,
    double mastery,
    int studentClass,
    String subject,
  ) async {
    try {
      final res = await http.get(
        Uri.parse(
          "$BASE_URL/questions/next?concept_id=$conceptId"
          "&mastery=$mastery&student_class=$studentClass&subject=$subject",
        ),
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (e) {
      debugPrint("Question error: $e");
    }
    return null;
  }

  static Future<Map<String, dynamic>?> submitAnswer(
    String studentId,
    String questionId,
    String answer,
    int timeTaken,
    bool hintUsed,
  ) async {
    try {
      final res = await http.post(
        Uri.parse("$BASE_URL/progress/submit"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "student_id": studentId,
          "question_id": questionId,
          "selected_answer": answer,
          "time_taken": timeTaken,
          "hint_used": hintUsed,
        }),
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (e) {
      debugPrint("Submit error: $e");
    }
    return null;
  }

  static Future<Map<String, dynamic>?> getProgress(String studentId) async {
    try {
      final res = await http.get(
        Uri.parse("$BASE_URL/progress/$studentId/summary"),
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (e) {
      debugPrint("Progress error: $e");
    }
    return null;
  }
}
