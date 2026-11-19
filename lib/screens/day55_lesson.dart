import 'dart:async';
import 'package:flutter/material.dart';

// =====================================================================
// DAY 55: BLUETOOTH LOW ENERGY (BLE) & GATT ARCHITECTURE
// ---------------------------------------------------------------------
// Modern enterprise Flutter apps frequently interface with external hardware:
// medical devices (glucose meters, ECGs), smart wearables, industrial IoT
// sensors, and automotive hardware.
//
// Key Concepts:
// 1. GAP (Generic Access Profile):
//    - Central (Flutter app / Client) scans for Peripherals (Sensors / Servers).
//    - Advertising packets contain device name, RSSI (signal strength), and Service UUIDs.
// 2. GATT (Generic Attribute Profile):
//    - Hierarchy: Profile -> Service (UUID) -> Characteristic (UUID) -> Descriptors.
//    - Operations: READ, WRITE (with/without response), NOTIFY (stream), INDICATE (ACKed stream).
// 3. MTU (Maximum Transmission Unit):
//    - Default BLE MTU is 23 bytes (3 bytes header = 20 bytes payload).
//    - Modern devices negotiate MTU up to 512 bytes for high-throughput data transfer.
// 4. Reactive Hardware Streams:
//    - Transforming raw byte payloads (Uint8List) into type-safe domain models
//      via Dart Streams and EventChannels.
// =====================================================================

class BleDeviceModel {
  final String id;
  final String name;
  final int rssi;
  final List<BleServiceModel> services;

  const BleDeviceModel({
    required this.id,
    required this.name,
    required this.rssi,
    required this.services,
  });
}

class BleServiceModel {
  final String uuid;
  final String name;
  final List<BleCharacteristicModel> characteristics;

  const BleServiceModel({
    required this.uuid,
    required this.name,
    required this.characteristics,
  });
}

class BleCharacteristicModel {
  final String uuid;
  final String name;
  final bool canRead;
  final bool canWrite;
  final bool canNotify;
  final String currentValue;

  const BleCharacteristicModel({
    required this.uuid,
    required this.name,
    required this.canRead,
    required this.canWrite,
    required this.canNotify,
    required this.currentValue,
  });

  BleCharacteristicModel copyWith({String? currentValue}) {
    return BleCharacteristicModel(
      uuid: uuid,
      name: name,
      canRead: canRead,
      canWrite: canWrite,
      canNotify: canNotify,
      currentValue: currentValue ?? this.currentValue,
    );
  }
}

class Day55LessonView extends StatefulWidget {
  const Day55LessonView({super.key});

  @override
  State<Day55LessonView> createState() => _Day55LessonViewState();
}

class _Day55LessonViewState extends State<Day55LessonView> {
  bool _isScanning = false;
  BleDeviceModel? _connectedDevice;
  bool _isSubscribed = false;
  Timer? _sensorStreamTimer;
  int _simulatedHeartRate = 72;
  String _lastRawHex = '0x00 0x48';
  int _negotiatedMtu = 23;
  String _writeStatus = 'Idle';

  // Sample peripheral catalog
  final List<BleDeviceModel> _discoveredDevices = [
    const BleDeviceModel(
      id: 'EC:2A:6F:89:12:44',
      name: 'CardioPro Smart Sensor',
      rssi: -58,
      services: [
        BleServiceModel(
          uuid: '0x180D',
          name: 'Heart Rate Service',
          characteristics: [
            BleCharacteristicModel(
              uuid: '0x2A37',
              name: 'Heart Rate Measurement',
              canRead: false,
              canWrite: false,
              canNotify: true,
              currentValue: '72 BPM',
            ),
            BleCharacteristicModel(
              uuid: '0x2A38',
              name: 'Body Sensor Location',
              canRead: true,
              canWrite: false,
              canNotify: false,
              currentValue: 'Chest (0x01)',
            ),
          ],
        ),
        BleServiceModel(
          uuid: '0x180F',
          name: 'Battery Service',
          characteristics: [
            BleCharacteristicModel(
              uuid: '0x2A19',
              name: 'Battery Level',
              canRead: true,
              canWrite: false,
              canNotify: true,
              currentValue: '94%',
            ),
          ],
        ),
      ],
    ),
    const BleDeviceModel(
      id: 'AA:BB:CC:33:44:55',
      name: 'SafeLock Gateway Beacon',
      rssi: -82,
      services: [
        BleServiceModel(
          uuid: '0xFFE0',
          name: 'Custom Lock Control',
          characteristics: [
            BleCharacteristicModel(
              uuid: '0xFFE1',
              name: 'Lock Actuator Command',
              canRead: true,
              canWrite: true,
              canNotify: false,
              currentValue: 'LOCKED (0x00)',
            ),
          ],
        ),
      ],
    ),
  ];

  @override
  void dispose() {
    _sensorStreamTimer?.cancel();
    super.dispose();
  }

  void _toggleScan() {
    setState(() {
      _isScanning = !_isScanning;
      if (!_isScanning && _connectedDevice == null) {
        // scan stopped
      }
    });
  }

  void _connect(BleDeviceModel device) {
    setState(() {
      _isScanning = false;
      _connectedDevice = device;
      _negotiatedMtu = 247; // Simulated standard MTU upgrade
      _writeStatus = 'Connected & MTU negotiated to 247 bytes';
    });
  }

  void _disconnect() {
    _sensorStreamTimer?.cancel();
    setState(() {
      _connectedDevice = null;
      _isSubscribed = false;
      _negotiatedMtu = 23;
      _writeStatus = 'Disconnected';
    });
  }

  void _toggleSubscription() {
    if (_connectedDevice == null) return;

    if (_isSubscribed) {
      _sensorStreamTimer?.cancel();
      setState(() {
        _isSubscribed = false;
      });
    } else {
      setState(() {
        _isSubscribed = true;
      });
      _sensorStreamTimer?.cancel();
      _sensorStreamTimer = Timer.periodic(const Duration(milliseconds: 1200), (timer) {
        if (!mounted || _connectedDevice == null) {
          timer.cancel();
          return;
        }
        setState(() {
          // fluctuate between 68 and 88 BPM
          _simulatedHeartRate = 68 + ((_simulatedHeartRate - 66 + 3) % 20);
          final hexBpm = _simulatedHeartRate.toRadixString(16).padLeft(2, '0').toUpperCase();
          _lastRawHex = '0x00 0x$hexBpm';
        });
      });
    }
  }

  void _sendLockCommand(String command, String hexByte) {
    setState(() {
      _writeStatus = 'Sent $command ($hexByte) -> Characteristic 0xFFE1 ACK received';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 55: Bluetooth LE & GATT'),
        backgroundColor: const Color(0xFF0C2461),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Concept Header Card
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
                      Icon(Icons.bluetooth_searching, color: Color(0xFF54A0FF)),
                      SizedBox(width: 8),
                      Text(
                        'BLE GAP & GATT Architecture',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Bluetooth Low Energy differs fundamentally from classic Bluetooth: '
                    'devices sleep 99% of the time, conserving power. The Central (Flutter app) '
                    'scans for GAP advertisements, connects, and navigates the GATT tree '
                    '(Services -> Characteristics) to read, write, or stream real-time sensor packets.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // BLE Hierarchy Diagram Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'GATT Profile Structure',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  _buildGattHierarchyNode(
                    icon: Icons.developer_board,
                    title: 'GATT Profile (e.g. Heart Rate Profile)',
                    subtitle: 'Top-level definition of device functionality',
                    color: const Color(0xFF485460),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: _buildGattHierarchyNode(
                      icon: Icons.room_service_outlined,
                      title: 'Service UUID (e.g. 0x180D Heart Rate)',
                      subtitle: 'Logical grouping of related characteristics',
                      color: const Color(0xFF0984E3),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 40),
                    child: _buildGattHierarchyNode(
                      icon: Icons.data_object,
                      title: 'Characteristic (0x2A37 Heart Rate Value)',
                      subtitle: 'Data point supporting READ, WRITE, or NOTIFY',
                      color: const Color(0xFF00B894),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 60),
                    child: _buildGattHierarchyNode(
                      icon: Icons.description_outlined,
                      title: 'Client Characteristic Config (CCCD: 0x2902)',
                      subtitle: 'Descriptor written with [0x01, 0x00] to enable notifications',
                      color: const Color(0xFFE17055),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Interactive Scanner Section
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Central Scanner',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            _isScanning ? 'Scanning for nearby peripherals...' : 'Scanner idle',
                            style: TextStyle(
                              fontSize: 12,
                              color: _isScanning ? Colors.green : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        key: const Key('toggle_scan_button'),
                        onPressed: _connectedDevice == null ? _toggleScan : null,
                        icon: Icon(_isScanning ? Icons.stop : Icons.radar),
                        label: Text(_isScanning ? 'Stop Scan' : 'Start Scan'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isScanning ? Colors.redAccent : const Color(0xFF0984E3),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  if (_connectedDevice != null) ...[
                    // Connected Device banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F0FE),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF54A0FF)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.bluetooth_connected, color: Color(0xFF0984E3), size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _connectedDevice!.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                Text(
                                  'ID: ${_connectedDevice!.id}  •  MTU: $_negotiatedMtu bytes',
                                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            key: const Key('disconnect_button'),
                            onPressed: _disconnect,
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                            child: const Text('Disconnect'),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Discovered devices list
                    const Text(
                      'Discovered Peripherals (Advertisements):',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ..._discoveredDevices.map((device) {
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        color: Colors.grey.shade50,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF0984E3).withValues(alpha: 0.1),
                            child: const Icon(Icons.bluetooth, color: Color(0xFF0984E3)),
                          ),
                          title: Text(device.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: Text('${device.id} • Signal: ${device.rssi} dBm'),
                          trailing: ElevatedButton(
                            key: Key('connect_${device.id}'),
                            onPressed: () => _connect(device),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0984E3),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            child: const Text('Connect'),
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Active GATT Explorer (When connected)
          if (_connectedDevice != null) ...[
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.hub, color: Color(0xFF6C5CE7)),
                        SizedBox(width: 8),
                        Text(
                          'GATT Services & Characteristic Explorer',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Discovered ${_connectedDevice!.services.length} services on ${_connectedDevice!.name}:',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const Divider(height: 20),

                    // Iterate services
                    ..._connectedDevice!.services.map((service) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.folder_open, size: 20, color: Color(0xFF0984E3)),
                                const SizedBox(width: 8),
                                Text(
                                  service.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    service.uuid,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0984E3)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...service.characteristics.map((char) {
                              final isHeartRateStream = char.uuid == '0x2A37';
                              final isLockCommand = char.uuid == '0xFFE1';

                              return Container(
                                margin: const EdgeInsets.only(top: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          char.name,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                        ),
                                        const Spacer(),
                                        Text(
                                          char.uuid,
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        if (char.canRead) _badge('READ', Colors.teal),
                                        if (char.canWrite) _badge('WRITE', Colors.orange),
                                        if (char.canNotify) _badge('NOTIFY', Colors.purple),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    // Interactive notify demo for Heart Rate
                                    if (isHeartRateStream) ...[
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F2F6),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.favorite,
                                                  color: _isSubscribed ? Colors.red : Colors.grey,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _isSubscribed ? '$_simulatedHeartRate BPM' : 'Subscription Off',
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                ),
                                                const Spacer(),
                                                ElevatedButton(
                                                  key: const Key('notify_toggle_button'),
                                                  onPressed: _toggleSubscription,
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: _isSubscribed ? Colors.grey : const Color(0xFF6C5CE7),
                                                    foregroundColor: Colors.white,
                                                  ),
                                                  child: Text(_isSubscribed ? 'Unsubscribe' : 'Subscribe (Notify)'),
                                                ),
                                              ],
                                            ),
                                            if (_isSubscribed) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                'Raw GATT Packet: $_lastRawHex (Flags + 8-bit UInt Value)',
                                                style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.blueGrey),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ] else if (isLockCommand) ...[
                                      Row(
                                        children: [
                                          ElevatedButton.icon(
                                            key: const Key('lock_unlock_btn'),
                                            onPressed: () => _sendLockCommand('UNLOCK', '0x01'),
                                            icon: const Icon(Icons.lock_open, size: 16),
                                            label: const Text('Send UNLOCK (0x01)'),
                                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton.icon(
                                            key: const Key('lock_lock_btn'),
                                            onPressed: () => _sendLockCommand('LOCK', '0x00'),
                                            icon: const Icon(Icons.lock, size: 16),
                                            label: const Text('Send LOCK (0x00)'),
                                          ),
                                        ],
                                      ),
                                    ] else ...[
                                      Text(
                                        'Value: ${char.currentValue}',
                                        style: const TextStyle(fontSize: 12, color: Colors.black87),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.terminal, color: Colors.amber, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Operation Log: $_writeStatus',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Production Code Recipe Card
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
                        'Production Implementation Recipe',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '// Recommended library: flutter_blue_plus\n'
                    '// 1. Scan with Service Filtering\n'
                    'FlutterBluePlus.startScan(withServices: [Guid("180D")]);\n\n'
                    '// 2. Connect & Negotiate high-speed MTU\n'
                    'await device.connect(autoConnect: false);\n'
                    'if (Platform.isAndroid) await device.requestMtu(247);\n\n'
                    '// 3. Listen to Reactive Characteristic Notifications\n'
                    'await characteristic.setNotifyValue(true);\n'
                    'characteristic.lastValueStream.listen((bytes) {\n'
                    '  final flags = bytes[0];\n'
                    '  final bpm = bytes[1]; // UInt8 format\n'
                    '});',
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

  Widget _buildGattHierarchyNode({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.black54, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
