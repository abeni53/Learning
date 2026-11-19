import 'package:flutter/material.dart';

// =====================================================================
// DAY 59: MULTI-FLAVOR & ENVIRONMENT CONFIGURATION
// ---------------------------------------------------------------------
// Professional mobile development requires strict separation between
// Development, Staging, and Production environments.
//
// Key Concepts:
// 1. Android Product Flavors & iOS Schemes:
//    - Separate Bundle IDs (e.g. `com.app.store.dev` vs `com.app.store`) allow
//      developers to install Dev and Prod apps side-by-side on the same test phone.
// 2. Compile-Time Configurations:
//    - Using `--dart-define=FLAVOR=prod` or dedicated entry points:
//      `main_dev.dart`, `main_staging.dart`, `main_prod.dart`.
// 3. Strongly Typed Environment Config:
//    - Encapsulating Base URLs, API keys, Sentry DSNs, and feature flags
//      within an immutable `AppConfig` class injected at app startup.
// 4. Feature Flagging & Security:
//    - Disable verbose HTTP interceptors and debug banners in Production.
//    - Route payments to sandbox test cards in Dev/Staging vs live gateways in Prod.
// =====================================================================

enum AppFlavor {
  dev,
  staging,
  prod,
}

class FlavorConfig {
  final AppFlavor flavor;
  final String appName;
  final String applicationId;
  final String apiBaseUrl;
  final bool enableHttpLogging;
  final bool enableCrashReporting;
  final bool useMockPaymentGateway;
  final Color themeColor;

  const FlavorConfig({
    required this.flavor,
    required this.appName,
    required this.applicationId,
    required this.apiBaseUrl,
    required this.enableHttpLogging,
    required this.enableCrashReporting,
    required this.useMockPaymentGateway,
    required this.themeColor,
  });

  static const dev = FlavorConfig(
    flavor: AppFlavor.dev,
    appName: 'Store [DEV]',
    applicationId: 'com.company.store.dev',
    apiBaseUrl: 'https://dev-api.internal.company.io/v1',
    enableHttpLogging: true,
    enableCrashReporting: false,
    useMockPaymentGateway: true,
    themeColor: Color(0xFF10AC84),
  );

  static const staging = FlavorConfig(
    flavor: AppFlavor.staging,
    appName: 'Store [STAGING]',
    applicationId: 'com.company.store.staging',
    apiBaseUrl: 'https://staging-api.company.io/v1',
    enableHttpLogging: true,
    enableCrashReporting: true,
    useMockPaymentGateway: true,
    themeColor: Color(0xFFFF9F43),
  );

  static const prod = FlavorConfig(
    flavor: AppFlavor.prod,
    appName: 'Store',
    applicationId: 'com.company.store',
    apiBaseUrl: 'https://api.company.com/v1',
    enableHttpLogging: false,
    enableCrashReporting: true,
    useMockPaymentGateway: false,
    themeColor: Color(0xFF2E86DE),
  );
}

class Day59LessonView extends StatefulWidget {
  const Day59LessonView({super.key});

  @override
  State<Day59LessonView> createState() => _Day59LessonViewState();
}

class _Day59LessonViewState extends State<Day59LessonView> {
  AppFlavor _currentFlavor = AppFlavor.dev;
  String _apiTestResponse = 'No network call dispatched yet';
  bool _isTestingApi = false;

  FlavorConfig get _activeConfig {
    switch (_currentFlavor) {
      case AppFlavor.dev:
        return FlavorConfig.dev;
      case AppFlavor.staging:
        return FlavorConfig.staging;
      case AppFlavor.prod:
        return FlavorConfig.prod;
    }
  }

  void _dispatchApiPing() {
    setState(() {
      _isTestingApi = true;
      _apiTestResponse = 'Connecting to ${_activeConfig.apiBaseUrl}/health...';
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _isTestingApi = false;
        final headers = _activeConfig.enableHttpLogging
            ? '[VERBOSE LOG] Host: ${_activeConfig.apiBaseUrl} | MockGateway: ${_activeConfig.useMockPaymentGateway}'
            : '[PROD SECURE] Host: ${_activeConfig.apiBaseUrl} | SSL Pinning: ACTIVE';

        _apiTestResponse = 'HTTP 200 OK\n$headers\nPayload: {"status":"healthy", "flavor":"${_activeConfig.flavor.name}"}';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = _activeConfig;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 59: Multi-Flavor Configuration'),
        backgroundColor: const Color(0xFF10AC84),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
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
                      Icon(Icons.layers, color: Color(0xFF1DD1A1)),
                      SizedBox(width: 8),
                      Text(
                        'Flavors & Build Variant Isolation',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Enterprise apps must never touch production databases or live payment gateways during '
                    'development. Using Gradle productFlavors on Android and Xcode Schemes on iOS, '
                    'a single Flutter codebase cleanly branches into dev, staging, and prod builds.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Flavor Selector
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Active Build Variant (Flavor Switcher)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Simulate building the app with different entrypoint configs:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<AppFlavor>(
                    segments: const [
                      ButtonSegment(
                        value: AppFlavor.dev,
                        label: Text('Dev'),
                        icon: Icon(Icons.bug_report),
                      ),
                      ButtonSegment(
                        value: AppFlavor.staging,
                        label: Text('Staging'),
                        icon: Icon(Icons.rule),
                      ),
                      ButtonSegment(
                        value: AppFlavor.prod,
                        label: Text('Production'),
                        icon: Icon(Icons.verified),
                      ),
                    ],
                    selected: {_currentFlavor},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _currentFlavor = selection.first;
                        _apiTestResponse = 'Switched to ${_currentFlavor.name.toUpperCase()} environment';
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Environment Details & Device Badge Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: config.themeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.phone_android, color: config.themeColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              config.appName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              config.applicationId,
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontFamily: 'monospace'),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: config.themeColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          config.flavor.name.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Config parameters
                  _buildConfigParamRow('Target Base URL', config.apiBaseUrl, Icons.link),
                  _buildConfigParamRow(
                    'HTTP Logging Interceptor',
                    config.enableHttpLogging ? 'ENABLED (Verbose)' : 'DISABLED (Secure)',
                    Icons.terminal,
                    color: config.enableHttpLogging ? Colors.orange : Colors.green,
                  ),
                  _buildConfigParamRow(
                    'Crashlytics / Sentry Reporting',
                    config.enableCrashReporting ? 'ACTIVE' : 'INACTIVE',
                    Icons.security,
                    color: config.enableCrashReporting ? Colors.green : Colors.grey,
                  ),
                  _buildConfigParamRow(
                    'Payment Processor',
                    config.useMockPaymentGateway ? 'Mock Sandbox Gateway' : 'Live Stripe / Apple Pay',
                    Icons.credit_card,
                    color: config.useMockPaymentGateway ? Colors.orange : Colors.blue,
                  ),

                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    key: const Key('test_api_button'),
                    onPressed: _isTestingApi ? null : _dispatchApiPing,
                    icon: _isTestingApi
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.send_rounded),
                    label: Text('Test ${_activeConfig.flavor.name.toUpperCase()} API Ping'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: config.themeColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // API Response Terminal Output
          Card(
            color: const Color(0xFF2C3E50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.terminal, color: Color(0xFF1DD1A1), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Environment Gateway Ping Output',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E272E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _apiTestResponse,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFF55EFC4), height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Production Recipe Code Card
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
                        'Entrypoint & Command Line Recipe',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '// 1. Run Dev build with target entrypoint:\n'
                    'flutter run -t lib/main_dev.dart --flavor dev\n\n'
                    '// 2. Build Production App Bundle (AAB):\n'
                    'flutter build appbundle -t lib/main_prod.dart --flavor prod\n\n'
                    '// 3. In android/app/build.gradle.kts:\n'
                    'flavorDimensions += "default"\n'
                    'productFlavors {\n'
                    '    create("dev") {\n'
                    '        dimension = "default"\n'
                    '        applicationIdSuffix = ".dev"\n'
                    '        resValue("string", "app_name", "App [DEV]")\n'
                    '    }\n'
                    '    create("prod") {\n'
                    '        dimension = "default"\n'
                    '        resValue("string", "app_name", "App")\n'
                    '    }\n'
                    '}',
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

  Widget _buildConfigParamRow(String label, String value, IconData icon, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color ?? Colors.black87,
                    fontFamily: value.contains('http') || value.contains('.') ? 'monospace' : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
