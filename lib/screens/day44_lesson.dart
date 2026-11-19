import 'package:flutter/material.dart';

// =====================================================================
// DAY 44: SECURITY & BIOMETRIC AUTHENTICATION — App Lifecycle Privacy
// ---------------------------------------------------------------------
// Enterprise & Fintech Flutter apps require hardening against:
// 1. Unlocked phone theft (Biometric Lock / PIN challenge).
// 2. Sensitive screen caching (Hiding UI when the app goes into the background/app switcher).
// 3. Secure storage of cryptographic tokens & keys.
//
// In this lesson we explore:
// - AppLifecycleListener / WidgetsBindingObserver to detect when the user
//   leaves the app (blur/obscure sensitive content).
// - Simulating biometric challenge (FaceID / Fingerprint) & PIN fallback.
// - Auto-locking after inactivity.
// =====================================================================

class Day44LessonView extends StatefulWidget {
  const Day44LessonView({super.key});

  @override
  State<Day44LessonView> createState() => _Day44LessonViewState();
}

class _Day44LessonViewState extends State<Day44LessonView> with WidgetsBindingObserver {
  bool _isLocked = false;
  bool _isBackgrounded = false;
  bool _privacyShieldEnabled = true;
  bool _biometricsEnabled = true;

  String _pin = '';
  static const String _correctPin = '1234';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Detect app switcher / background states to guard sensitive financial/health data
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_privacyShieldEnabled) return;

    setState(() {
      if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
        _isBackgrounded = true;
      } else if (state == AppLifecycleState.resumed) {
        _isBackgrounded = false;
        // Optionally lock session when returning
        _isLocked = true;
      }
    });
  }

  void _onKeyPress(String digit) {
    if (_pin.length < 4) {
      setState(() {
        _pin += digit;
        _errorMessage = null;
      });

      if (_pin.length == 4) {
        _verifyPin();
      }
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _errorMessage = null;
      });
    }
  }

  void _verifyPin() {
    if (_pin == _correctPin) {
      setState(() {
        _isLocked = false;
        _pin = '';
        _errorMessage = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unlocked successfully!'), backgroundColor: Colors.teal),
      );
    } else {
      setState(() {
        _pin = '';
        _errorMessage = 'Incorrect PIN (Try: 1234)';
      });
    }
  }

  void _simulateBiometricAuth() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.fingerprint, color: Colors.blueAccent, size: 28),
            SizedBox(width: 10),
            Text('Biometric Auth', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Touch the fingerprint sensor or glance at FaceID.'),
            SizedBox(height: 20),
            Icon(Icons.touch_app, size: 48, color: Colors.blueAccent),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _isLocked = false;
                _pin = '';
                _errorMessage = null;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Biometrics verified!'), backgroundColor: Colors.teal),
              );
            },
            child: const Text('Simulate Match'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.security, color: Color(0xFFE63946)),
            SizedBox(width: 12),
            Text('Day 44: Security & Privacy'),
          ],
        ),
      ),
      body: Stack(
        children: [
          // 1. Real Sensitive App Content
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: const Color(0xFF1E293B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.account_balance_wallet, color: Colors.amber),
                          SizedBox(width: 8),
                          Text(
                            'Fintech Bank Balance (Sensitive)',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '\$48,920.50',
                        style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Account: **** **** **** 8821',
                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Privacy Shield (App Switcher Obscuring)'),
                      subtitle: const Text('Blurs screen when leaving app to prevent OS screenshot leaks'),
                      value: _privacyShieldEnabled,
                      activeColor: Colors.teal,
                      onChanged: (val) => setState(() => _privacyShieldEnabled = val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Enable Biometrics'),
                      subtitle: const Text('Allow Fingerprint & FaceID login'),
                      value: _biometricsEnabled,
                      activeColor: Colors.teal,
                      onChanged: (val) => setState(() => _biometricsEnabled = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() => _isLocked = true),
                      icon: const Icon(Icons.lock_outline),
                      label: const Text('Lock Screen Now'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE63946),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 2. Privacy Shield Overlay (shown when backgrounded in task switcher)
          if (_isBackgrounded)
            Container(
              color: Colors.black,
              width: double.infinity,
              height: double.infinity,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.shield, color: Colors.tealAccent, size: 64),
                    SizedBox(height: 16),
                    Text(
                      'Protected Content Hidden',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

          // 3. PIN / Biometric Lock Screen Overlay
          if (_isLocked && !_isBackgrounded)
            Container(
              color: const Color(0xFF0F172A),
              width: double.infinity,
              height: double.infinity,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_person, size: 48, color: Colors.tealAccent),
                    const SizedBox(height: 12),
                    const Text(
                      'Enter Security PIN',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    const Text('Default demo PIN is 1234', style: TextStyle(color: Colors.white54, fontSize: 13)),
                    const SizedBox(height: 16),

                    // PIN Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        final isFilled = index < _pin.length;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isFilled ? Colors.tealAccent : Colors.white24,
                          ),
                        );
                      }),
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Keypad Grid
                    SizedBox(
                      width: 250,
                      child: Column(
                        children: [
                          for (var row = 0; row < 3; row++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  for (var col = 1; col <= 3; col++)
                                    _buildKeyButton('${row * 3 + col}'),
                                ],
                              ),
                            ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (_biometricsEnabled)
                                IconButton(
                                  icon: const Icon(Icons.fingerprint, color: Colors.tealAccent, size: 28),
                                  onPressed: _simulateBiometricAuth,
                                )
                              else
                                const SizedBox(width: 48),
                              _buildKeyButton('0'),
                              IconButton(
                                icon: const Icon(Icons.backspace_outlined, color: Colors.white70, size: 24),
                                onPressed: _onBackspace,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKeyButton(String label) {
    return InkWell(
      onTap: () => _onKeyPress(label),
      borderRadius: BorderRadius.circular(35),
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.08),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
