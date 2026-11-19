import 'dart:async';
import 'package:flutter/material.dart';

// =====================================================================
// DAY 57: BACKGROUND PROCESSING, WORKMANAGER & PERIODIC SYNC
// ---------------------------------------------------------------------
// When a user leaves an app, the OS aggressively terminates background
// threads to preserve battery life and RAM (Android Doze Mode & iOS App Refresh).
// Standard Dart Timers or Isolates die within seconds of suspension.
//
// For guaranteed execution (e.g. syncing offline drafts, uploading photos,
// periodic cache cleaning), production apps use native task schedulers:
// - Android: WorkManager (Guaranteed execution with constraint-based triggers)
// - iOS: BGAppRefreshTask & BGProcessingTask (OS-metered execution windows)
//
// Key Concepts:
// 1. Headless Entrypoint:
//    - `@pragma('vm:entry-point')` tells the Dart AOT compiler NOT to tree-shake
//      the background callback dispatcher even if no UI code references it directly.
// 2. Hardware Constraints:
//    - NetworkType.connected (or unmetered Wi-Fi to protect mobile data)
//    - requiresCharging: true (avoids battery drain)
//    - requiresBatteryNotLow: true (stops execution under 15% charge)
// 3. Execution Contracts:
//    - Android WorkManager enforces a minimum 15-minute interval for periodic tasks.
//    - Failed tasks retry with exponential backoff.
// =====================================================================

enum TaskExecutionState {
  idle,
  enqueued,
  waitingForConstraints,
  running,
  succeeded,
  failed,
}

class BackgroundTaskSpec {
  final String id;
  final String title;
  final String description;
  final bool isPeriodic;
  final String interval;
  final IconData icon;

  const BackgroundTaskSpec({
    required this.id,
    required this.title,
    required this.description,
    required this.isPeriodic,
    required this.interval,
    required this.icon,
  });
}

class ExecutionLogEntry {
  final String taskName;
  final String timestamp;
  final String result;
  final String constraintsMet;

  const ExecutionLogEntry({
    required this.taskName,
    required this.timestamp,
    required this.result,
    required this.constraintsMet,
  });
}

class Day57LessonView extends StatefulWidget {
  const Day57LessonView({super.key});

  @override
  State<Day57LessonView> createState() => _Day57LessonViewState();
}

class _Day57LessonViewState extends State<Day57LessonView> {
  // Task specifications
  final List<BackgroundTaskSpec> _tasks = const [
    BackgroundTaskSpec(
      id: 'sync_orders',
      title: 'Periodic Order & Catalog Sync',
      description: 'Syncs delta updates and product pricing in the background.',
      isPeriodic: true,
      interval: 'Every 15 min (OS Minimum)',
      icon: Icons.sync,
    ),
    BackgroundTaskSpec(
      id: 'upload_receipts',
      title: 'Batch Receipt Upload Queue',
      description: 'Compresses and pushes queued offline receipt images.',
      isPeriodic: false,
      interval: 'One-Off Execution',
      icon: Icons.cloud_upload_outlined,
    ),
    BackgroundTaskSpec(
      id: 'clean_cache',
      title: 'Cache Prune & Log Compaction',
      description: 'Purges SQLite WAL logs and images older than 14 days.',
      isPeriodic: true,
      interval: 'Daily (24 Hours)',
      icon: Icons.cleaning_services_outlined,
    ),
  ];

  late String _selectedTaskId;

  // Simulated Device Hardware States
  bool _deviceIsCharging = true;
  bool _deviceOnWifi = true;
  bool _deviceBatteryAdequate = true;

  // Task Constraints Required
  bool _reqCharging = true;
  bool _reqWifi = true;
  bool _reqBatteryNotLow = true;

  TaskExecutionState _currentState = TaskExecutionState.idle;
  String _stateDetail = 'No active task enqueued';
  Timer? _lifecycleTimer;

  final List<ExecutionLogEntry> _executionLogs = [
    const ExecutionLogEntry(
      taskName: 'Periodic Order & Catalog Sync',
      timestamp: '10:14:02 AM',
      result: 'SUCCEEDED (Delta 14 items)',
      constraintsMet: 'Wi-Fi: YES, Charging: YES',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedTaskId = _tasks.first.id;
  }

  @override
  void dispose() {
    _lifecycleTimer?.cancel();
    super.dispose();
  }

  bool get _areConstraintsSatisfied {
    if (_reqCharging && !_deviceIsCharging) return false;
    if (_reqWifi && !_deviceOnWifi) return false;
    if (_reqBatteryNotLow && !_deviceBatteryAdequate) return false;
    return true;
  }

  void _enqueueSelectedTask() {
    _lifecycleTimer?.cancel();

    setState(() {
      _currentState = TaskExecutionState.enqueued;
      _stateDetail = 'Task registered with OS JobScheduler / WorkManager.';
    });

    _lifecycleTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _checkAndRunTask();
    });
  }

  void _checkAndRunTask() {
    if (_currentState == TaskExecutionState.idle ||
        _currentState == TaskExecutionState.succeeded) {
      return;
    }

    if (!_areConstraintsSatisfied) {
      setState(() {
        _currentState = TaskExecutionState.waitingForConstraints;
        final missing = <String>[];
        if (_reqCharging && !_deviceIsCharging) missing.add('Charger');
        if (_reqWifi && !_deviceOnWifi) missing.add('Wi-Fi');
        if (_reqBatteryNotLow && !_deviceBatteryAdequate) missing.add('Battery > 15%');
        _stateDetail = 'Blocked by OS Constraints: Waiting for ${missing.join(', ')}';
      });
      return;
    }

    // Constraints are satisfied: Run the headless Dart isolate task
    setState(() {
      _currentState = TaskExecutionState.running;
      _stateDetail = 'Spawning headless Dart isolate via @pragma("vm:entry-point")...';
    });

    _lifecycleTimer?.cancel();
    _lifecycleTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final task = _tasks.firstWhere((t) => t.id == _selectedTaskId);
      setState(() {
        _currentState = TaskExecutionState.succeeded;
        _stateDetail = 'Work completed with Result.success(). State persisted.';
        _executionLogs.insert(
          0,
          ExecutionLogEntry(
            taskName: task.title,
            timestamp: '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}:${DateTime.now().second.toString().padLeft(2, '0')}',
            result: 'SUCCEEDED',
            constraintsMet: 'Wi-Fi: ${_deviceOnWifi ? "YES" : "NO"}, Charging: ${_deviceIsCharging ? "YES" : "NO"}',
          ),
        );
      });
    });
  }

  void _cancelActiveTask() {
    _lifecycleTimer?.cancel();
    setState(() {
      _currentState = TaskExecutionState.idle;
      _stateDetail = 'Task cancelled via Workmanager().cancelByUniqueName().';
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeTask = _tasks.firstWhere((t) => t.id == _selectedTaskId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 57: WorkManager & Background Sync'),
        backgroundColor: const Color(0xFF1B1464),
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
                      Icon(Icons.schedule, color: Color(0xFF00D2D3)),
                      SizedBox(width: 8),
                      Text(
                        'Reliable Background Processing',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Standard Dart code ceases execution when an app is suspended. '
                    'To sync data, process uploads, or prune databases reliably without draining '
                    'user battery, production Flutter apps delegate jobs to native OS schedulers '
                    '(WorkManager on Android and BGProcessingTask on iOS) with strict hardware constraints.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Device Hardware Simulator Bar
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Device Hardware State (Simulated Environment)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Toggle hardware conditions to see how the OS scheduler defers or awakens tasks:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildToggleTile(
                          keyStr: 'sim_toggle_charging',
                          title: 'Charging',
                          subtitle: _deviceIsCharging ? 'Connected' : 'On Battery',
                          icon: _deviceIsCharging ? Icons.power : Icons.battery_alert,
                          isActive: _deviceIsCharging,
                          color: Colors.amber.shade800,
                          onTap: () {
                            setState(() => _deviceIsCharging = !_deviceIsCharging);
                            _checkAndRunTask();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildToggleTile(
                          keyStr: 'sim_toggle_wifi',
                          title: 'Network',
                          subtitle: _deviceOnWifi ? 'Unmetered Wi-Fi' : 'Mobile Data (3G)',
                          icon: _deviceOnWifi ? Icons.wifi : Icons.signal_cellular_alt,
                          isActive: _deviceOnWifi,
                          color: const Color(0xFF0984E3),
                          onTap: () {
                            setState(() => _deviceOnWifi = !_deviceOnWifi);
                            _checkAndRunTask();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Task Selector
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Background Work Target',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ..._tasks.map((task) {
                    final isSelected = task.id == _selectedTaskId;
                    return Card(
                      key: Key('task_card_${task.id}'),
                      color: isSelected ? const Color(0xFF1B1464).withValues(alpha: 0.08) : Colors.grey.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF1B1464) : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF1B1464).withValues(alpha: 0.1),
                          child: Icon(task.icon, color: const Color(0xFF1B1464)),
                        ),
                        title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text('${task.description}\nCadence: ${task.interval}', style: const TextStyle(fontSize: 12)),
                        onTap: () {
                          setState(() {
                            _selectedTaskId = task.id;
                            _currentState = TaskExecutionState.idle;
                            _stateDetail = 'Selected: ${task.title}';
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

          // Constraints & Dispatcher Console
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${activeTask.title} Policy & Constraints',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 12),

                  // Constraints checkboxes
                  CheckboxListTile(
                    key: const Key('constraint_charging_cb'),
                    title: const Text('Requires Device Charging', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Protects user battery by running intensive work while plugged in.', style: TextStyle(fontSize: 11)),
                    value: _reqCharging,
                    dense: true,
                    onChanged: (val) {
                      setState(() => _reqCharging = val ?? false);
                      _checkAndRunTask();
                    },
                  ),
                  CheckboxListTile(
                    key: const Key('constraint_wifi_cb'),
                    title: const Text('Requires Unmetered Wi-Fi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Prevents expensive mobile cellular data consumption.', style: TextStyle(fontSize: 11)),
                    value: _reqWifi,
                    dense: true,
                    onChanged: (val) {
                      setState(() => _reqWifi = val ?? false);
                      _checkAndRunTask();
                    },
                  ),
                  const Divider(height: 20),

                  // Scheduler Live State Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _getStateColor(_currentState).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _getStateColor(_currentState)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(_getStateIcon(_currentState), color: _getStateColor(_currentState), size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'Status: ${_getStateLabel(_currentState)}',
                              style: TextStyle(fontWeight: FontWeight.bold, color: _getStateColor(_currentState), fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(_stateDetail, style: const TextStyle(fontSize: 12, color: Colors.black87)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Dispatch buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const Key('enqueue_task_button'),
                          onPressed: _currentState == TaskExecutionState.running ? null : _enqueueSelectedTask,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Enqueue Job in WorkManager'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B1464),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        key: const Key('cancel_task_button'),
                        onPressed: _currentState != TaskExecutionState.idle ? _cancelActiveTask : null,
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text('Cancel Job'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Execution History Log
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.history, color: Colors.blueGrey),
                      SizedBox(width: 8),
                      Text(
                        'WorkManager Execution Log',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._executionLogs.map((log) {
                    return Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(log.taskName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                Text('${log.timestamp} • ${log.constraintsMet}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                              ],
                            ),
                          ),
                          Text(log.result, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Code recipe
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
                        'Headless Background Dispatcher Setup',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '// 1. Mandatory top-level headless entrypoint:\n'
                    '@pragma(\'vm:entry-point\')\n'
                    'void callbackDispatcher() {\n'
                    '  Workmanager().executeTask((taskName, inputData) async {\n'
                    '    switch (taskName) {\n'
                    '      case \'sync_orders\':\n'
                    '        await OrderSyncService.syncDelta();\n'
                    '        break;\n'
                    '    }\n'
                    '    return Future.value(true); // Return false on error for backoff\n'
                    '  });\n'
                    '}\n\n'
                    '// 2. Register periodic job with constraints:\n'
                    'Workmanager().registerPeriodicTask(\n'
                    '  "unique_sync_id",\n'
                    '  "sync_orders",\n'
                    '  frequency: const Duration(minutes: 15),\n'
                    '  constraints: Constraints(\n'
                    '    networkType: NetworkType.unmetered,\n'
                    '    requiresCharging: true,\n'
                    '  ),\n'
                    ');',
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

  Widget _buildToggleTile({
    required String keyStr,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isActive,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: Key(keyStr),
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isActive ? color.withValues(alpha: 0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isActive ? color : Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, color: isActive ? color : Colors.grey, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isActive ? color : Colors.black87)),
                  Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStateColor(TaskExecutionState state) {
    switch (state) {
      case TaskExecutionState.idle:
        return Colors.grey;
      case TaskExecutionState.enqueued:
        return Colors.blue;
      case TaskExecutionState.waitingForConstraints:
        return Colors.orange;
      case TaskExecutionState.running:
        return const Color(0xFF6C5CE7);
      case TaskExecutionState.succeeded:
        return Colors.green;
      case TaskExecutionState.failed:
        return Colors.red;
    }
  }

  IconData _getStateIcon(TaskExecutionState state) {
    switch (state) {
      case TaskExecutionState.idle:
        return Icons.hourglass_empty;
      case TaskExecutionState.enqueued:
        return Icons.playlist_add_check;
      case TaskExecutionState.waitingForConstraints:
        return Icons.pause_circle_outline;
      case TaskExecutionState.running:
        return Icons.autorenew;
      case TaskExecutionState.succeeded:
        return Icons.check_circle;
      case TaskExecutionState.failed:
        return Icons.error_outline;
    }
  }

  String _getStateLabel(TaskExecutionState state) {
    switch (state) {
      case TaskExecutionState.idle:
        return 'IDLE';
      case TaskExecutionState.enqueued:
        return 'ENQUEUED';
      case TaskExecutionState.waitingForConstraints:
        return 'WAITING (Constraints Unmet)';
      case TaskExecutionState.running:
        return 'RUNNING (Isolate Active)';
      case TaskExecutionState.succeeded:
        return 'SUCCEEDED';
      case TaskExecutionState.failed:
        return 'FAILED';
    }
  }
}
