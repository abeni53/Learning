import 'package:flutter/material.dart';

class Day82LessonView extends StatefulWidget {
  const Day82LessonView({super.key});
  @override
  State<Day82LessonView> createState() => _Day82LessonViewState();
}

class _Day82LessonViewState extends State<Day82LessonView> {
  int _selectedTrack = 0;
  int _selectedPlatform = 0;

  static const _tracks = [
    'Internal (QA)',
    'Beta / TestFlight',
    'Staged 10%',
    'Production 100%',
  ];
  static const _trackDescs = [
    'Audience: Internal team & QA testers (instant propagation).\nGate: Automated unit/widget tests pass.\nGoal: Smoke-test release-mode AOT build & obfuscation.',
    'Audience: Opt-in beta users & external testers.\nGate: Zero P0 crashes over 48h.\nGoal: Validate real-world device fragmentation & push notifications.',
    'Audience: 10% of production users.\nGate: Crash-free sessions ≥ 99.5% & ANR < 0.47%.\nRollback: Halt rollout in Play Console / phased release pause in App Store.',
    'Audience: 100% of users.\nGate: Metrics & revenue funnels stable after 72h.\nNext: Tag git release (v1.4.2+42) and archive dSYM / ProGuard mapping files.',
  ];

  static const _platforms = [
    'Android (.aab)',
    'iOS (.ipa + Match)',
    'CI Secrets',
  ];
  static const _platformDescs = [
    'Command: flutter build appbundle --release --obfuscate --split-debug-info=build/symbols\nSigning: upload-keystore.jks referenced via android/key.properties.\nNever commit .jks or key.properties to git!',
    'Command: flutter build ipa --release --obfuscate --split-debug-info=build/symbols\nSigning: fastlane match syncs distribution certs & provisioning profiles from an encrypted private repo.',
    'Store base64-encoded keystore, App Store Connect API key (.p8), and MATCH_PASSWORD in GitHub Actions Encrypted Secrets — decode at build time and clean up.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 82 · Store Release & Fastlane')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🚀 Store Release Automation',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Build release artifacts: .aab (Google Play) & .ipa (App Store)\n'
                    '• Code signing: Android upload keystore & iOS fastlane match\n'
                    '• Versioning: pubspec.yaml `1.4.2+42` (--build-name / --build-number)\n'
                    '• Staged rollouts: 10% → 50% → 100% with crash-free rate gates\n'
                    '• Archive ProGuard mappings & dSYMs for Crashlytics symbolication',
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
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🚦 Release Track & Rollout Gate',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_tracks.length, (i) {
                      final selected = i == _selectedTrack;
                      return ChoiceChip(
                        label: Text(_tracks[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedTrack = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _trackDescs[_selectedTrack],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🔐 Code Signing & Artifact Inspector',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_platforms.length, (i) {
                      final selected = i == _selectedPlatform;
                      return ChoiceChip(
                        label: Text(_platforms[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF00B894),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedPlatform = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _platformDescs[_selectedPlatform],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Fastfile Release Lane',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'platform :android do\n'
                    '  lane :deploy_staged do\n'
                    '    upload_to_play_store(\n'
                    '      track: \'production\',\n'
                    '      rollout: \'0.1\',\n'
                    '      aab: \'../build/app/outputs/bundle/release/app-release.aab\',\n'
                    '    )\n'
                    '  end\n'
                    'end',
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
