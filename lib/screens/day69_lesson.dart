import 'package:flutter/material.dart';

class Day69LessonView extends StatefulWidget {
  const Day69LessonView({super.key});

  @override
  State<Day69LessonView> createState() => _Day69LessonViewState();
}

class _Day69LessonViewState extends State<Day69LessonView> {
  // ── TLS Certificate Pinning Simulator ───────────────────────────────
  String _serverCert = 'primary'; // 'primary', 'backup', 'rogue'
  bool _pinningEnabled = true;

  // ── Security Audit Checklist ────────────────────────────────────────
  final Map<String, bool> _auditChecks = {
    'Tokens stored in Keychain / Keystore (flutter_secure_storage)': false,
    'Release built with --obfuscate --split-debug-info': false,
    'No secret API keys hardcoded in Dart or .env assets': false,
    'TLS certificate pinning with primary + backup SPKI pins': false,
    'Screenshot / app-switcher blur enabled on sensitive screens': false,
  };

  @override
  Widget build(BuildContext context) {
    final bool pinAllowed = !_pinningEnabled || _serverCert != 'rogue';
    final double auditScore =
        _auditChecks.values.where((v) => v).length / _auditChecks.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 69 · Security Hardening'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Concept Card ──────────────────────────────────────────
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🔐 Mobile App Security Essentials',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Anything shipped inside the APK/IPA can be reverse-engineered\n'
                    '• Keep private API secrets on your backend proxy, not in Flutter\n'
                    '• Use Keychain/Keystore for auth tokens — never SharedPreferences\n'
                    '• Pin SPKI public key hashes + always include a backup pin\n'
                    '• Enable Dart symbol obfuscation on every store release',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── TLS Certificate Pinning Simulator ─────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🛡️ TLS Certificate Pinning Simulator',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    key: const Key('pinning_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enforce SPKI Pinning'),
                    value: _pinningEnabled,
                    onChanged: (v) => setState(() => _pinningEnabled = v),
                  ),
                  const Text(
                    'Simulate presented server certificate:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        key: const Key('cert_primary'),
                        label: const Text('Primary Pin'),
                        selected: _serverCert == 'primary',
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: _serverCert == 'primary' ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _serverCert = 'primary'),
                      ),
                      ChoiceChip(
                        key: const Key('cert_backup'),
                        label: const Text('Backup Pin'),
                        selected: _serverCert == 'backup',
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: _serverCert == 'backup' ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _serverCert = 'backup'),
                      ),
                      ChoiceChip(
                        key: const Key('cert_rogue'),
                        label: const Text('MITM Proxy Cert'),
                        selected: _serverCert == 'rogue',
                        selectedColor: Colors.redAccent,
                        labelStyle: TextStyle(
                          color: _serverCert == 'rogue' ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _serverCert = 'rogue'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pinAllowed
                          ? Colors.green.withAlpha(25)
                          : Colors.red.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      pinAllowed
                          ? _serverCert == 'rogue'
                              ? '⚠️ Connected (UNPINNED — vulnerable to MITM!)'
                              : '✅ TLS Handshake Verified ($_serverCert pin matched)'
                          : '🛑 Handshake Aborted: Unknown SPKI hash (MITM blocked)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: pinAllowed && _serverCert != 'rogue'
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Security Audit Checklist ──────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '🔎 Release Security Audit',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Text(
                        '${(auditScore * 100).round()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0175C2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._auditChecks.entries.map((entry) {
                    return CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 13,
                          decoration: entry.value
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      value: entry.value,
                      onChanged: (v) => setState(
                        () => _auditChecks[entry.key] = v ?? false,
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: auditScore,
                    backgroundColor: Colors.grey.shade200,
                    color: const Color(0xFF00B894),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Production Recipe ─────────────────────────────────────
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Obfuscated Release Build Command',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'flutter build appbundle \\\n'
                    '  --release \\\n'
                    '  --obfuscate \\\n'
                    '  --split-debug-info=build/symbols \\\n'
                    '  --dart-define=API_URL=https://api.prod.app\n'
                    '\n'
                    '// Never commit build/symbols or .jks keystores!',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.greenAccent,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
