import 'dart:async';
import 'package:flutter/material.dart';

// =====================================================================
// DAY 56: DEFERRED COMPONENTS & DYNAMIC FEATURE DELIVERY
// ---------------------------------------------------------------------
// In enterprise mobile development, app download size directly correlates
// with user conversion and retention rates.
//
// Flutter compiles Dart code AOT into native binary code (libapp.so).
// By default, every screen, algorithm, and heavy library is bundled into
// the initial app download.
//
// With Deferred Components (Play Feature Delivery / Dynamic Code Splitting):
// 1. Dart's `deferred as` syntax splits code into isolated shared objects (.so).
// 2. Heavy features (AR engines, 3D viewers, document scanners) remain on Google Play.
// 3. The Flutter engine calls `loadLibrary()` at runtime to download and mount
//    the chunk only when the user actually accesses that feature.
// 4. Fallback architectures ensure graceful offline handling and retry mechanisms.
// =====================================================================

enum ModuleLoadStatus {
  notInstalled,
  downloading,
  installed,
  failed,
}

class DeferredModuleItem {
  final String id;
  final String name;
  final String size;
  final IconData icon;
  final String description;
  final Color themeColor;

  const DeferredModuleItem({
    required this.id,
    required this.name,
    required this.size,
    required this.icon,
    required this.description,
    required this.themeColor,
  });
}

class Day56LessonView extends StatefulWidget {
  const Day56LessonView({super.key});

  @override
  State<Day56LessonView> createState() => _Day56LessonViewState();
}

class _Day56LessonViewState extends State<Day56LessonView> {
  // Available on-demand modules
  final List<DeferredModuleItem> _modules = const [
    DeferredModuleItem(
      id: 'ar_viewer',
      name: 'AR 3D Model Explorer',
      size: '6.4 MB',
      icon: Icons.view_in_ar,
      description: 'Filament 3D rendering pipeline and surface plane detection.',
      themeColor: Color(0xFF6C5CE7),
    ),
    DeferredModuleItem(
      id: 'pdf_engine',
      name: 'Vector PDF Report Generator',
      size: '3.1 MB',
      icon: Icons.picture_as_pdf,
      description: 'Full font embedding, cryptographic signing and SVG charts.',
      themeColor: Color(0xFFE17055),
    ),
    DeferredModuleItem(
      id: 'ml_ocr',
      name: 'On-Device OCR & Barcode ML',
      size: '8.7 MB',
      icon: Icons.document_scanner,
      description: 'TFLite quantized vision models for receipt & passport parsing.',
      themeColor: Color(0xFF00B894),
    ),
  ];

  late String _selectedModuleId;
  final Map<String, ModuleLoadStatus> _moduleStatus = {};
  final Map<String, double> _moduleProgress = {};
  Timer? _downloadTimer;
  bool _simulateNetworkError = false;

  @override
  void initState() {
    super.initState();
    _selectedModuleId = _modules.first.id;
    for (final m in _modules) {
      _moduleStatus[m.id] = ModuleLoadStatus.notInstalled;
      _moduleProgress[m.id] = 0.0;
    }
  }

  @override
  void dispose() {
    _downloadTimer?.cancel();
    super.dispose();
  }

  void _triggerLoadModule(String moduleId) {
    if (_moduleStatus[moduleId] == ModuleLoadStatus.installed) return;

    setState(() {
      _moduleStatus[moduleId] = ModuleLoadStatus.downloading;
      _moduleProgress[moduleId] = 0.0;
    });

    _downloadTimer?.cancel();
    _downloadTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        final current = _moduleProgress[moduleId] ?? 0.0;

        if (_simulateNetworkError && current >= 0.5) {
          timer.cancel();
          _moduleStatus[moduleId] = ModuleLoadStatus.failed;
          return;
        }

        if (current >= 1.0) {
          timer.cancel();
          _moduleStatus[moduleId] = ModuleLoadStatus.installed;
          _moduleProgress[moduleId] = 1.0;
        } else {
          _moduleProgress[moduleId] = (current + 0.1).clamp(0.0, 1.0);
        }
      });
    });
  }

  void _uninstallModule(String moduleId) {
    _downloadTimer?.cancel();
    setState(() {
      _moduleStatus[moduleId] = ModuleLoadStatus.notInstalled;
      _moduleProgress[moduleId] = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeModule = _modules.firstWhere((m) => m.id == _selectedModuleId);
    final status = _moduleStatus[activeModule.id] ?? ModuleLoadStatus.notInstalled;
    final progress = _moduleProgress[activeModule.id] ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 56: Deferred Components'),
        backgroundColor: const Color(0xFF2C3E50),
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
                      Icon(Icons.dashboard_customize, color: Color(0xFF00D2D3)),
                      SizedBox(width: 8),
                      Text(
                        'AOT Code Splitting & Dynamic Modules',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'App size is critical for conversion. Instead of loading every screen into '
                    'libapp.so, Flutter uses `deferred as` and `loadLibrary()` to carve out '
                    'on-demand chunks. The core app installs instantly in seconds, while complex '
                    'features stream in smoothly on first touch.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Bundle Size Impact Comparison Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bundle Size Impact Analysis',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  _buildSizeBar(
                    label: 'Monolithic Single AOT (Default)',
                    sizeLabel: '28.4 MB download',
                    fraction: 1.0,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 10),
                  _buildSizeBar(
                    label: 'Base Deferred Core (Fast Install)',
                    sizeLabel: '10.2 MB initial (-64%)',
                    fraction: 0.36,
                    color: const Color(0xFF00B894),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'On-demand feature modules are fetched dynamically in the background via Play Feature Delivery.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Dynamic Feature Modules Selector
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dynamic Module Catalog',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select an on-demand component to inspect its download and mounting lifecycle:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  ..._modules.map((module) {
                    final isSelected = module.id == _selectedModuleId;
                    final modStatus = _moduleStatus[module.id] ?? ModuleLoadStatus.notInstalled;

                    return Card(
                      key: Key('module_card_${module.id}'),
                      color: isSelected ? module.themeColor.withValues(alpha: 0.08) : Colors.grey.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected ? module.themeColor : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: module.themeColor.withValues(alpha: 0.15),
                          child: Icon(module.icon, color: module.themeColor),
                        ),
                        title: Text(module.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text('${module.description} • Chunk: ${module.size}'),
                        trailing: _buildStatusChip(modStatus),
                        onTap: () {
                          setState(() {
                            _selectedModuleId = module.id;
                          });
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Active Module Controller & Mount Preview
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(activeModule.icon, color: activeModule.themeColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${activeModule.name} Control Panel',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Simulation Controls
                  Row(
                    children: [
                      Checkbox(
                        key: const Key('sim_error_checkbox'),
                        value: _simulateNetworkError,
                        onChanged: (val) {
                          setState(() {
                            _simulateNetworkError = val ?? false;
                          });
                        },
                      ),
                      const Expanded(
                        child: Text(
                          'Simulate Network Interruption mid-download',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Actions depending on state
                  if (status == ModuleLoadStatus.notInstalled) ...[
                    ElevatedButton.icon(
                      key: const Key('load_module_button'),
                      onPressed: () => _triggerLoadModule(activeModule.id),
                      icon: const Icon(Icons.cloud_download),
                      label: Text('Download & Mount ${activeModule.size} Module'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: activeModule.themeColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 44),
                      ),
                    ),
                  ] else if (status == ModuleLoadStatus.downloading) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Streaming compiled chunk (libapp_deferred.so)...', style: TextStyle(fontSize: 12)),
                            Text('${(progress * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progress,
                          color: activeModule.themeColor,
                          backgroundColor: Colors.grey.shade200,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ] else if (status == ModuleLoadStatus.installed) ...[
                    // Mounted Feature State
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.check_circle, color: Colors.green, size: 24),
                              SizedBox(width: 8),
                              Text(
                                'Module Successfully Mounted & Linked!',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'The symbol tables for ${activeModule.name} have been dynamically merged into the '
                            'running Dart VM memory space. Code execution is now immediate with zero latency.',
                            style: const TextStyle(fontSize: 12, color: Colors.black87),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            key: const Key('uninstall_module_button'),
                            onPressed: () => _uninstallModule(activeModule.id),
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            label: const Text('Unmount / Reset Simulation', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    ),
                  ] else if (status == ModuleLoadStatus.failed) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.error_outline, color: Colors.red, size: 24),
                              SizedBox(width: 8),
                              Text(
                                'Deferred Loading Failed (Network Timeout)',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Production Error Boundary Triggered: The app caught the DeferredComponentException '
                            'without crashing the host process.',
                            style: TextStyle(fontSize: 12, color: Colors.black87),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            key: const Key('retry_load_button'),
                            onPressed: () {
                              setState(() {
                                _simulateNetworkError = false;
                              });
                              _triggerLoadModule(activeModule.id);
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry Download'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              foregroundColor: Colors.white,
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
          const SizedBox(height: 16),

          // Code architecture breakdown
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
                        'Deferred Component Implementation',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '// 1. In your Dart code:\n'
                    'import \'package:ar_core/ar_view.dart\' deferred as ar_view;\n\n'
                    '// 2. Wrap in an asynchronous loader wrapper:\n'
                    'Future<Widget> loadArView() async {\n'
                    '  await ar_view.loadLibrary(); // Streams .so from Play Core\n'
                    '  return ar_view.ArScreenWidget();\n'
                    '}\n\n'
                    '// 3. In pubspec.yaml configure the split module:\n'
                    'flutter:\n'
                    '  deferred-components:\n'
                    '    - name: ar_module\n'
                    '      libraries:\n'
                    '        - package:ar_core/ar_view.dart',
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

  Widget _buildSizeBar({
    required String label,
    required String sizeLabel,
    required double fraction,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(sizeLabel, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: fraction,
          color: color,
          backgroundColor: Colors.grey.shade200,
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
        ),
      ],
    );
  }

  Widget _buildStatusChip(ModuleLoadStatus status) {
    switch (status) {
      case ModuleLoadStatus.notInstalled:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text('On-Demand', style: TextStyle(fontSize: 11, color: Colors.black54)),
        );
      case ModuleLoadStatus.downloading:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case ModuleLoadStatus.installed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.green.shade100,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text('Mounted', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
        );
      case ModuleLoadStatus.failed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.red.shade100,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text('Failed', style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold)),
        );
    }
  }
}
