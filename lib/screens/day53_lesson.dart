import 'package:flutter/material.dart';

// =====================================================================
// DAY 53: SECURE TOKEN STORAGE, BIOMETRICS & ENCRYPTION AT REST
// ---------------------------------------------------------------------
// In production Flutter apps (especially Fintech, Healthcare, & SaaS),
// saving sensitive user tokens or authentication cookies in plaintext
// inside SharedPreferences is a major security vulnerability.
//
// On rooted Android or jailbroken iOS devices, SharedPreferences XML files
// can be inspected by any local file explorer.
//
// Industry standard solution:
// 1. Android: Keystore + EncryptedSharedPreferences (AES-256).
// 2. iOS: Keychain Services (hardware-backed Secure Enclave).
// 3. Automated In-Memory Scrubbing: Wiping memory tokens upon logout.
// 4. Biometric-bound keys: Tokens that can only be decrypted when
//    the user supplies a verified FaceID / Fingerprint signature.
// =====================================================================

class VaultEntry {
  final String key;
  final String encryptedCiphertext;
  final String decryptedValue;
  final bool isSensitive;

  const VaultEntry({
    required this.key,
    required this.encryptedCiphertext,
    required this.decryptedValue,
    this.isSensitive = true,
  });
}

class Day53LessonView extends StatefulWidget {
  const Day53LessonView({super.key});

  @override
  State<Day53LessonView> createState() => _Day53LessonViewState();
}

class _Day53LessonViewState extends State<Day53LessonView> {
  bool _biometricUnlockRequired = true;
  bool _isVaultUnlocked = false;

  final List<VaultEntry> _vaultEntries = [
    const VaultEntry(
      key: 'jwt_access_token',
      encryptedCiphertext: 'enc_aes256_9f81c2b5e7d4a1...',
      decryptedValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.user_882',
    ),
    const VaultEntry(
      key: 'refresh_token',
      encryptedCiphertext: 'enc_aes256_3b1a8d9e7c5f20...',
      decryptedValue: 'ref_9921_secret_hardware_key_prod',
    ),
    const VaultEntry(
      key: 'api_encryption_salt',
      encryptedCiphertext: 'enc_aes256_a2f7c0d1e8b4e9...',
      decryptedValue: 'salt_k9x2m4p8z1q5',
    ),
  ];

  void _authenticateAndUnlock() {
    setState(() {
      _isVaultUnlocked = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hardware Keychain / Keystore decrypted successfully!'),
        backgroundColor: Colors.teal,
      ),
    );
  }

  void _lockVault() {
    setState(() {
      _isVaultUnlocked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 53: Secure Storage & Encryption'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Concept banner
          Card(
            color: const Color(0xFF1E272E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.vpn_key, color: Color(0xFFFFA801)),
                      SizedBox(width: 8),
                      Text(
                        'Hardware Enclave vs SharedPreferences',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'SharedPreferences writes plain XML. FlutterSecureStorage delegates to '
                    'iOS Keychain and Android Keystore, where cryptographic keys never leave '
                    'hardware security chips.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Vault Controls
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isVaultUnlocked ? 'Vault Status: UNLOCKED' : 'Vault Status: LOCKED (AES-256)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _isVaultUnlocked ? Colors.teal : Colors.orange[800],
                        ),
                      ),
                      IconButton(
                        icon: Icon(_isVaultUnlocked ? Icons.lock_open : Icons.lock),
                        onPressed: _isVaultUnlocked ? _lockVault : _authenticateAndUnlock,
                        tooltip: _isVaultUnlocked ? 'Lock Vault' : 'Decrypt Vault',
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  SwitchListTile(
                    title: const Text('Require Biometrics for Decryption'),
                    subtitle: const Text('Requires FaceID / Fingerprint before releasing keys'),
                    value: _biometricUnlockRequired,
                    activeColor: const Color(0xFFFFA801),
                    onChanged: (val) => setState(() => _biometricUnlockRequired = val),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isVaultUnlocked ? _lockVault : _authenticateAndUnlock,
                    icon: Icon(_isVaultUnlocked ? Icons.lock : Icons.fingerprint),
                    label: Text(_isVaultUnlocked ? 'Scrub Memory & Lock' : 'Decrypt with Hardware Key'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isVaultUnlocked ? Colors.blueGrey : const Color(0xFFFFA801),
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Encrypted vs Plaintext Inspector
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hardware Vault Entries', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  ..._vaultEntries.map((entry) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.shield, size: 16, color: Colors.blueGrey),
                              const SizedBox(width: 6),
                              Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isVaultUnlocked ? 'Decrypted (In-Memory):' : 'Stored Ciphertext (Disk):',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isVaultUnlocked ? entry.decryptedValue : entry.encryptedCiphertext,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _isVaultUnlocked ? Colors.teal : Colors.blueGrey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
