import 'package:flutter/material.dart';

class Day5LessonView extends StatefulWidget {
  const Day5LessonView({super.key});

  @override
  State<Day5LessonView> createState() => _Day5LessonViewState();
}

class _Day5LessonViewState extends State<Day5LessonView> {
  // GlobalKey to control the Form state
  final _formKey = GlobalKey<FormState>();

  // Controllers for each text field
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Toggle password visibility
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Track password strength for the bonus feature
  String _passwordStrength = '';
  Color _strengthColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    // Listen to password changes for live strength indicator
    _passwordController.addListener(_checkPasswordStrength);
  }

  @override
  void dispose() {
    // ALWAYS dispose controllers to prevent memory leaks!
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Password strength checker — runs on every keystroke
  void _checkPasswordStrength() {
    final password = _passwordController.text;
    setState(() {
      if (password.isEmpty) {
        _passwordStrength = '';
        _strengthColor = Colors.grey;
      } else if (password.length < 6) {
        _passwordStrength = 'Weak 🔴';
        _strengthColor = Colors.red;
      } else if (password.length < 10 &&
          !RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
        _passwordStrength = 'Medium 🟡';
        _strengthColor = Colors.orange;
      } else if (password.length >= 10 &&
          RegExp(r'[A-Z]').hasMatch(password) &&
          RegExp(r'[0-9]').hasMatch(password) &&
          RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
        _passwordStrength = 'Strong 🟢';
        _strengthColor = Colors.green;
      } else {
        _passwordStrength = 'Medium 🟡';
        _strengthColor = Colors.orange;
      }
    });
  }

  // Submit handler
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // All fields passed validation!
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.greenAccent),
              SizedBox(width: 8),
              Text('Registration Successful! 🎉'),
            ],
          ),
          backgroundColor: const Color(0xFF1B5E20),
          duration: const Duration(seconds: 3),
        ),
      );

      // Clear all fields after success
      _emailController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.app_registration, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 5: Forms & Validation'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- HEADER BANNER ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00C853), Color(0xFF00E676)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    label: Text('Day 5 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.white24,
                    side: BorderSide.none,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'User Input & Form Validation',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'TextEditingController, GlobalKey<FormState>, RegExp email validation, and password strength.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- REGISTRATION FORM ---
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '📝 Registration Form',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),

                      // --- EMAIL FIELD ---
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email Address',
                          hintText: 'name@example.com',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email is required';
                          }
                          // Regex: must have text@text.text format
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                            return 'Enter a valid email (e.g. name@gmail.com)';
                          }
                          return null; // null = valid!
                        },
                      ),
                      const SizedBox(height: 16),

                      // --- PASSWORD FIELD ---
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() => _obscurePassword = !_obscurePassword);
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 4),

                      // --- PASSWORD STRENGTH INDICATOR ---
                      if (_passwordStrength.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 12, bottom: 8),
                          child: Text(
                            'Strength: $_passwordStrength',
                            style: TextStyle(
                              color: _strengthColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),

                      // --- CONFIRM PASSWORD FIELD ---
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() => _obscureConfirm = !_obscureConfirm);
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match!';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // --- SUBMIT BUTTON ---
                      ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Register',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- CODE EXPLANATION CARDS ---
            _buildCodeCard(
              title: '1. TextEditingController',
              icon: Icons.edit_note,
              color: Colors.blue,
              explanation: 'Controllers let you read, set, and listen to text field changes programmatically. '
                  'Always call .dispose() in your State dispose() method to free memory.',
              code: 'final _controller = TextEditingController();\n\n'
                  '// Read value\n'
                  'String text = _controller.text;\n\n'
                  '// Listen to changes\n'
                  '_controller.addListener(() {\n'
                  '  print(_controller.text);\n'
                  '});\n\n'
                  '// MUST dispose!\n'
                  '@override\n'
                  'void dispose() {\n'
                  '  _controller.dispose();\n'
                  '  super.dispose();\n'
                  '}',
            ),
            const SizedBox(height: 12),

            _buildCodeCard(
              title: '2. Form + GlobalKey',
              icon: Icons.assignment_outlined,
              color: Colors.teal,
              explanation: 'Form groups multiple TextFormFields together. GlobalKey<FormState> lets you '
                  'trigger .validate() on ALL fields at once with one button press.',
              code: 'final _formKey = GlobalKey<FormState>();\n\n'
                  'Form(\n'
                  '  key: _formKey,\n'
                  '  child: TextFormField(\n'
                  '    validator: (value) {\n'
                  '      if (value!.isEmpty) return "Required";\n'
                  '      return null; // null = valid\n'
                  '    },\n'
                  '  ),\n'
                  ')\n\n'
                  '// Validate all fields:\n'
                  '_formKey.currentState!.validate()',
            ),
            const SizedBox(height: 12),

            _buildCodeCard(
              title: '3. RegExp Validation',
              icon: Icons.pattern,
              color: Colors.orange,
              explanation: 'Regular expressions (regex) let you check if text matches a specific pattern. '
                  'Email format: text@domain.ext',
              code: "// Email pattern\n"
                  "RegExp(r'^[\\w-\\.]+@([\\w-]+\\.)+[\\w-]{2,4}\$')\n"
                  "  .hasMatch(email)\n\n"
                  "// Has uppercase letter\n"
                  "RegExp(r'[A-Z]').hasMatch(password)\n\n"
                  "// Has special character\n"
                  "RegExp(r'[!@#\$%^&*]').hasMatch(password)",
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeCard({
    required String title,
    required IconData icon,
    required Color color,
    required String explanation,
    required String code,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withAlpha(40),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(explanation, style: const TextStyle(fontSize: 13)),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Colors.greenAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
