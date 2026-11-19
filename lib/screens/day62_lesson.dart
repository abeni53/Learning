import 'dart:async';
import 'package:flutter/material.dart';

// =====================================================================
// DAY 62: FASTLANE AUTOMATION, APP STORE CONNECT & PLAY PUBLISHING
// ---------------------------------------------------------------------
// Releasing mobile apps manually (creating provisioning profiles, dragging IPAs
// into Transporter, taking 50 localized screenshots) is slow, repetitive,
// and prone to human error.
//
// Fastlane is the open-source industry standard for automating deployment:
// 1. iOS Code Signing with `match`:
//    - Solves iOS certificate chaos across team members by storing encrypted
//      certificates and provisioning profiles in a secure private Git repository.
// 2. Play Console Publishing with `supply`:
//    - Uses a Google Service Account JSON key to upload AABs, changelogs,
//      and manage staged rollout percentages (e.g. 5% -> 20% -> 100%).
// 3. Fastfile Lanes:
//    - Simple Ruby scripts defining reproducible deployment pipelines:
//      `lane :beta` and `lane :release`.
// 4. Staged Phased Rollouts:
//    - Releasing updates gradually to catch crashes early before impacting
//      100% of the active user base.
// =====================================================================

enum LaneTarget {
  androidBeta,
  iosTestFlight,
  androidProductionRollout,
}

class FastlaneStep {
  final String title;
  final String tool;
  final String detail;
  final IconData icon;

  const FastlaneStep({
    required this.title,
    required this.tool,
    required this.detail,
    required this.icon,
  });
}

class Day62LessonView extends StatefulWidget {
  const Day62LessonView({super.key});

  @override
  State<Day62LessonView> createState() => _Day62LessonViewState();
}

class _Day62LessonViewState extends State<Day62LessonView> {
  LaneTarget _selectedTarget = LaneTarget.androidBeta;

  // Staged rollout percentage
  double _rolloutPercentage = 10.0;
  bool _crashSpikeDetected = false;

  // Lane execution state
  bool _isExecutingLane = false;
  int _currentStepIndex = -1;
  Timer? _laneStepTimer;
  int _buildNumber = 42;
  String _fastlaneLog = 'Fastlane CLI ready. Select a lane and tap "Execute Lane".';

  final List<FastlaneStep> _steps = const [
    FastlaneStep(
      title: '1. Credentials & Auth',
      tool: 'app_store_connect_api_key / gapp_service_account',
      detail: 'Authenticates with App Store Connect p8 key or Google Cloud JSON.',
      icon: Icons.key_outlined,
    ),
    FastlaneStep(
      title: '2. Increment Version & Build',
      tool: 'increment_version_number / flutter pub get',
      detail: 'Bumps pubspec.yaml build number and syncs git tags.',
      icon: Icons.tag,
    ),
    FastlaneStep(
      title: '3. Provisioning & Signing',
      tool: 'match(type: "appstore") / android_keystore',
      detail: 'Syncs encrypted certificates from private repo with zero friction.',
      icon: Icons.lock_outline,
    ),
    FastlaneStep(
      title: '4. Build Artifact',
      tool: 'build_app(workspace: "Runner.xcworkspace") / gradle(task: "bundle")',
      detail: 'AOT compiles signed, obfuscated release IPA or AAB.',
      icon: Icons.build_circle_outlined,
    ),
    FastlaneStep(
      title: '5. Deploy & Distribute',
      tool: 'upload_to_testflight / upload_to_play_store',
      detail: 'Dispatches binary, release notes, and notifies internal QA testers.',
      icon: Icons.rocket_launch,
    ),
  ];

  @override
  void dispose() {
    _laneStepTimer?.cancel();
    super.dispose();
  }

  void _executeLane() {
    _laneStepTimer?.cancel();

    setState(() {
      _isExecutingLane = true;
      _currentStepIndex = 0;
      _buildNumber++;
      _fastlaneLog = '[14:22:04] 🚀 Starting Fastlane lane: ${_getLaneCommand(_selectedTarget)}\n'
          '[14:22:04] Incrementing build number to $_buildNumber...\n';
    });

    _advanceStep();
  }

  void _advanceStep() {
    if (_currentStepIndex >= _steps.length) {
      setState(() {
        _isExecutingLane = false;
        _fastlaneLog += '\n🎉 [SUCCESS] Fastlane finished successfully! Binary distributed with build #$_buildNumber.';
      });
      return;
    }

    final step = _steps[_currentStepIndex];
    setState(() {
      _fastlaneLog += '> [Step ${_currentStepIndex + 1}/${_steps.length}] ${step.title} (${step.tool})...\n';
    });

    _laneStepTimer?.cancel();
    _laneStepTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;

      setState(() {
        _fastlaneLog += '  ✔ Verified in 0.6s\n';
        _currentStepIndex++;
      });

      _advanceStep();
    });
  }

  void _resetSimulation() {
    _laneStepTimer?.cancel();
    setState(() {
      _isExecutingLane = false;
      _currentStepIndex = -1;
      _fastlaneLog = 'Fastlane CLI ready. Select a lane and tap "Execute Lane".';
    });
  }

  String _getLaneCommand(LaneTarget target) {
    switch (target) {
      case LaneTarget.androidBeta:
        return 'bundle exec fastlane android beta';
      case LaneTarget.iosTestFlight:
        return 'bundle exec fastlane ios beta';
      case LaneTarget.androidProductionRollout:
        return 'bundle exec fastlane android promote_to_production rollout:${_rolloutPercentage.toInt()}%';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 62: Fastlane & Store Publishing'),
        backgroundColor: const Color(0xFF006266),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Concept Banner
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
                      Icon(Icons.rocket, color: Color(0xFF00CEC9)),
                      SizedBox(width: 8),
                      Text(
                        'Fastlane & App Store Publishing',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Fastlane eliminates manual deployment headaches: it syncs team certificates '
                    'via `match`, automates build increments, compiles signed IPAs/AABs, and dispatches '
                    'staged rollouts to TestFlight and Google Play Tracks with a single terminal command.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Lane Selection Studio Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Fastlane Deployment Target',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose a publishing pipeline to simulate its end-to-end execution:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<LaneTarget>(
                    segments: const [
                      ButtonSegment(
                        value: LaneTarget.androidBeta,
                        label: Text('Android Beta'),
                        icon: Icon(Icons.android),
                      ),
                      ButtonSegment(
                        value: LaneTarget.iosTestFlight,
                        label: Text('TestFlight'),
                        icon: Icon(Icons.apple),
                      ),
                      ButtonSegment(
                        value: LaneTarget.androidProductionRollout,
                        label: Text('Play Prod'),
                        icon: Icon(Icons.public),
                      ),
                    ],
                    selected: {_selectedTarget},
                    onSelectionChanged: _isExecutingLane
                        ? null
                        : (selection) {
                            setState(() {
                              _selectedTarget = selection.first;
                              _currentStepIndex = -1;
                              _fastlaneLog = 'Selected lane: ${_getLaneCommand(_selectedTarget)}';
                            });
                          },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Phased Rollout Slider (If Android Prod selected)
          if (_selectedTarget == LaneTarget.androidProductionRollout) ...[
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Google Play Staged Rollout',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _crashSpikeDetected ? Colors.red : const Color(0xFF006266),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _crashSpikeDetected ? 'ROLLOUT HALTED (Crash Spike)' : '${_rolloutPercentage.toInt()}% Active Users',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Slider(
                      value: _rolloutPercentage,
                      min: 1,
                      max: 100,
                      divisions: 99,
                      activeColor: const Color(0xFF006266),
                      label: '${_rolloutPercentage.toInt()}%',
                      onChanged: (val) {
                        setState(() {
                          _rolloutPercentage = val;
                          _crashSpikeDetected = val >= 75; // Simulate crash threshold at high rollout
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text('1% Canary', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        Text('10% Internal', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        Text('50% Staged', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        Text('100% Full Release', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    if (_crashSpikeDetected)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          '⚠️ Crashlytics detected > 1.8% crash rate! Fastlane halt_rollout hook triggered.',
                          style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Step Progress Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Fastlane Steps Execution',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        'Target Build #$_buildNumber',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF006266)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._steps.asMap().entries.map((entry) {
                    final index = entry.key;
                    final step = entry.value;

                    final isCurrent = index == _currentStepIndex;
                    final isCompleted = _currentStepIndex > index;

                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? Colors.green.shade50
                            : isCurrent
                                ? Colors.blue.shade50
                                : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isCompleted
                              ? Colors.green.shade300
                              : isCurrent
                                  ? Colors.blue.shade300
                                  : Colors.grey.shade300,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            step.icon,
                            color: isCompleted
                                ? Colors.green
                                : isCurrent
                                    ? Colors.blue
                                    : Colors.grey,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(step.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text(step.detail, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                              ],
                            ),
                          ),
                          if (isCurrent)
                            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          else if (isCompleted)
                            const Icon(Icons.check_circle, color: Colors.green, size: 20)
                          else
                            const Icon(Icons.circle_outlined, color: Colors.grey, size: 18),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const Key('btn_execute_lane'),
                          onPressed: _isExecutingLane ? null : _executeLane,
                          icon: _isExecutingLane
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.play_arrow),
                          label: Text(_isExecutingLane ? 'Running Lane...' : 'Execute Lane'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF006266),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        key: const Key('btn_reset_lane'),
                        onPressed: _resetSimulation,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Terminal Output Card
          Card(
            color: const Color(0xFF0D1117),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.terminal, color: Color(0xFF55EFC4), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Fastlane Terminal Stream',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF30363D)),
                    ),
                    child: Text(
                      _fastlaneLog,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Color(0xFF7EE787),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Fastfile Code Recipe Card
          Card(
            color: const Color(0xFF2D3436),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.code, color: Color(0xFF00CEC9)),
                      SizedBox(width: 8),
                      Text(
                        'Production Fastfile Definition',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'default_platform(:android)\n\n'
                    'platform :android do\n'
                    '  desc "Deploy to Internal Testing Track"\n'
                    '  lane :beta do\n'
                    '    gradle(task: "clean bundleRelease")\n'
                    '    upload_to_play_store(\n'
                    '      track: "internal",\n'
                    '      json_key: ENV["GAPP_JSON_KEY"],\n'
                    '      aab: "../build/app/outputs/bundle/release/app-release.aab"\n'
                    '    )\n'
                    '  end\n'
                    'end\n\n'
                    'platform :ios do\n'
                    '  desc "Sync Signing & Upload to TestFlight"\n'
                    '  lane :beta do\n'
                    '    match(type: "appstore", readonly: is_ci)\n'
                    '    build_app(scheme: "Runner")\n'
                    '    upload_to_testflight\n'
                    '  end\n'
                    'end',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Color(0xFF55EFC4),
                      height: 1.4,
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
}
