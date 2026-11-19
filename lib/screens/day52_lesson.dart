import 'package:flutter/material.dart';

// =====================================================================
// DAY 52: PLATFORM CHANNELS & METHODCHANNEL INTEROP
// ---------------------------------------------------------------------
// While Flutter provides thousands of multiplatform plugins, enterprise
// apps often need direct interaction with native Android (Kotlin/Java)
// and iOS (Swift/Obj-C) APIs:
//
// 1. MethodChannel: Request-response communication between Dart and native.
// 2. EventChannel: Continuous streams of native events (e.g. step counter,
//    accelerometer sensor, Bluetooth scanning).
// 3. BasicMessageChannel: Custom serialized binary or string messages.
// 4. PlatformView: Embedding native Android Views / iOS UIViews directly
//    inside the Flutter widget tree (e.g. native map SDKs, camera feeds).
//
// In this lesson we master:
// - MethodChannel architecture and message encoding.
// - Simulating native battery level, OS hardware details, and vibration.
// - Handling MissingPluginException and native exception boundaries.
// =====================================================================

class NativeDevicePlatformMock {
  // MethodChannel simulator mimicking 'com.example.app/device'
  static Future<dynamic> invokeMethod(String method, [dynamic arguments]) async {
    // Simulate IPC bridge latency
    await Future.delayed(const Duration(milliseconds: 350));

    switch (method) {
      case 'getBatteryLevel':
        return 84; // 84% battery
      case 'getDeviceManufacturer':
        return 'Google Tensor G4 (Pixel 9 Pro)';
      case 'triggerHapticFeedback':
        return true;
      case 'getBiometricHardwareSupport':
        return {'fingerprint': true, 'face': true, 'iris': false};
      default:
        throw UnimplementedError('Native method "$method" not implemented on this host.');
    }
  }
}

class Day52LessonView extends StatefulWidget {
  const Day52LessonView({super.key});

  @override
  State<Day52LessonView> createState() => _Day52LessonViewState();
}

class _Day52LessonViewState extends State<Day52LessonView> {
  int? _batteryLevel;
  String? _deviceModel;
  Map<String, dynamic>? _biometricsInfo;
  bool _isLoading = false;
  String? _lastNativeCall;
  String? _errorMessage;

  Future<void> _fetchBattery() async {
    setState(() {
      _isLoading = true;
      _lastNativeCall = 'MethodChannel("com.example.app/device").invokeMethod("getBatteryLevel")';
      _errorMessage = null;
    });

    try {
      final level = await NativeDevicePlatformMock.invokeMethod('getBatteryLevel');
      setState(() {
        _batteryLevel = level as int;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchHardwareInfo() async {
    setState(() {
      _isLoading = true;
      _lastNativeCall = 'MethodChannel("com.example.app/device").invokeMethod("getDeviceManufacturer")';
      _errorMessage = null;
    });

    try {
      final model = await NativeDevicePlatformMock.invokeMethod('getDeviceManufacturer');
      final bio = await NativeDevicePlatformMock.invokeMethod('getBiometricHardwareSupport');
      setState(() {
        _deviceModel = model as String;
        _biometricsInfo = bio as Map<String, dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _simulateMissingPlugin() async {
    setState(() {
      _isLoading = true;
      _lastNativeCall = 'MethodChannel("com.example.app/device").invokeMethod("unsupportedNativeSensor")';
      _errorMessage = null;
    });

    try {
      await NativeDevicePlatformMock.invokeMethod('unsupportedNativeSensor');
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 52: Platform Channels & Native Interop'),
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
                      Icon(Icons.phone_android, color: Color(0xFF00CEC9)),
                      SizedBox(width: 8),
                      Text(
                        'MethodChannel (Dart <-> Kotlin / Swift)',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'MethodChannel uses asynchronous binary serialization across the '
                    'Flutter engine boundary to invoke native Android/iOS functions and receive typed return values.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: MethodChannel Actions
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Native Method Invocations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _fetchBattery,
                        icon: const Icon(Icons.battery_charging_full),
                        label: const Text('Read Native Battery'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00CEC9),
                          foregroundColor: Colors.black87,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _fetchHardwareInfo,
                        icon: const Icon(Icons.memory),
                        label: const Text('Read Device Info'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade700,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isLoading ? null : _simulateMissingPlugin,
                        icon: const Icon(Icons.warning_amber),
                        label: const Text('Test Unimplemented Method'),
                      ),
                    ],
                  ),

                  if (_isLoading) ...[
                    const SizedBox(height: 16),
                    const Center(child: CircularProgressIndicator()),
                  ],

                  if (_lastNativeCall != null) ...[
                    const SizedBox(height: 16),
                    const Text('Last Bridge Call:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _lastNativeCall!,
                        style: const TextStyle(fontFamily: 'monospace', color: Colors.cyanAccent, fontSize: 11),
                      ),
                    ),
                  ],

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Native Telemetry Results
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Native Hardware Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.battery_std, color: Colors.green),
                    title: const Text('Native Battery Level'),
                    trailing: Text(
                      _batteryLevel != null ? '$_batteryLevel%' : 'Not polled',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: _batteryLevel != null ? Colors.green : Colors.grey,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.devices, color: Colors.blueAccent),
                    title: const Text('Device Model (OEM)'),
                    subtitle: Text(_deviceModel ?? 'Tap "Read Device Info" to query'),
                  ),
                  if (_biometricsInfo != null) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Biometric Hardware Support (Native Map):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 6),
                          Text(
                            _biometricsInfo.toString(),
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.blueGrey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
