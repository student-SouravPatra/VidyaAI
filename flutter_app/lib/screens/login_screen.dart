import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../services/api_service.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _loading = false;
  String _lang = "hindi";
  int _class = 6;
  bool _isRegister = false;

  void _submit() async {
    if (_nameCtrl.text.isEmpty || _pwCtrl.text.isEmpty) return;
    setState(() => _loading = true);
    Map<String, dynamic>? data;
    if (_isRegister) {
      data = await ApiService.register(
        _nameCtrl.text,
        _lang,
        _class,
        _pwCtrl.text,
      );
    } else {
      data = await ApiService.login(_nameCtrl.text, _pwCtrl.text);
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (data != null && mounted) {
      context.read<StudentProvider>().setStudent(data);
      Navigator.pushReplacementNamed(context, "/home");
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Invalid credentials!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.school, size: 72, color: Color(0xFF1A73E8)),
              const SizedBox(height: 16),
              const Text(
                "VidyaAI",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDeco("Your Name", Icons.person),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pwCtrl,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDeco("Password", Icons.lock),
              ),
              if (_isRegister) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _lang,
                  dropdownColor: const Color(0xFF1A2A3A),
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDeco("Language", Icons.language),
                  items:
                      [
                            "hindi",
                            "bengali",
                            "tamil",
                            "telugu",
                            "marathi",
                            "kannada",
                            "english",
                          ]
                          .map(
                            (l) => DropdownMenuItem(
                              value: l,
                              child: Text(
                                l,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                          .toList(),
                  onChanged: (v) => setState(() => _lang = v!),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _class,
                  dropdownColor: const Color(0xFF1A2A3A),
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDeco("Class", Icons.class_),
                  items: List.generate(5, (i) => i + 6)
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(
                            "Class $c",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _class = v!),
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A73E8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _isRegister ? "Register" : "Login",
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => setState(() => _isRegister = !_isRegister),
                child: Text(
                  _isRegister
                      ? "Already have account? Login"
                      : "New student? Register here",
                  style: const TextStyle(color: Color(0xFFBBDEFB)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.grey),
    prefixIcon: Icon(icon, color: const Color(0xFF1A73E8)),
    filled: true,
    fillColor: const Color(0xFF1A2A3A),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );
}
