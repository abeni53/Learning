import 'package:flutter/material.dart';

// =====================================================================
// DAY 43: OFFLINE-FIRST ARCHITECTURE — Sync Queues & Connectivity
// ---------------------------------------------------------------------
// In real-world apps, network access is unreliable (tunnels, elevators,
// spotty mobile data).
//
// Naive app approach:
//   User taps "Save" -> Network call fails -> Error dialog -> User loses work.
//
// Professional "Offline-First" approach:
//   1. Optimistic UI: Write to Local Cache immediately.
//   2. Enqueue Action: Place mutation in a pending Sync Queue.
//   3. When network reconnects: Flush the Sync Queue in background.
//   4. Conflict Resolution: Update local cache with server timestamps.
// =====================================================================

enum SyncStatus { synced, pendingSync, syncing, error }

class OfflineTask {
  final String id;
  final String title;
  final bool isCompleted;
  final SyncStatus syncStatus;
  final DateTime localTimestamp;

  const OfflineTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.syncStatus = SyncStatus.synced,
    required this.localTimestamp,
  });

  OfflineTask copyWith({
    String? title,
    bool? isCompleted,
    SyncStatus? syncStatus,
  }) {
    return OfflineTask(
      id: id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      syncStatus: syncStatus ?? this.syncStatus,
      localTimestamp: localTimestamp,
    );
  }
}

class Day43LessonView extends StatefulWidget {
  const Day43LessonView({super.key});

  @override
  State<Day43LessonView> createState() => _Day43LessonViewState();
}

class _Day43LessonViewState extends State<Day43LessonView> {
  // Simulated network switch
  bool _isOnline = false;

  // Local storage cache representation
  final List<OfflineTask> _tasks = [
    OfflineTask(
      id: 'task-1',
      title: 'Review production pull requests',
      isCompleted: true,
      syncStatus: SyncStatus.synced,
      localTimestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    OfflineTask(
      id: 'task-2',
      title: 'Design offline cache architecture',
      isCompleted: false,
      syncStatus: SyncStatus.synced,
      localTimestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  // The Outbox / Pending mutations queue
  final List<String> _pendingQueue = [];

  final TextEditingController _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  void _toggleNetwork(bool value) {
    setState(() {
      _isOnline = value;
    });

    if (_isOnline && _pendingQueue.isNotEmpty) {
      _syncPendingChanges();
    }
  }

  void _addTask() {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;

    final newId = 'task-${DateTime.now().millisecondsSinceEpoch}';
    final newTask = OfflineTask(
      id: newId,
      title: title,
      localTimestamp: DateTime.now(),
      // If offline, mark as pendingSync and queue for later
      syncStatus: _isOnline ? SyncStatus.synced : SyncStatus.pendingSync,
    );

    setState(() {
      _tasks.insert(0, newTask);
      if (!_isOnline) {
        _pendingQueue.add(newId);
      }
      _taskController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isOnline
              ? 'Task saved & synced to remote server!'
              : 'Saved locally in cache. Queued for background sync.',
        ),
        backgroundColor: _isOnline ? Colors.teal : Colors.orange[800],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleTask(String id) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        final current = _tasks[index];
        _tasks[index] = current.copyWith(
          isCompleted: !current.isCompleted,
          syncStatus: _isOnline ? SyncStatus.synced : SyncStatus.pendingSync,
        );

        if (!_isOnline && !_pendingQueue.contains(id)) {
          _pendingQueue.add(id);
        }
      }
    });

    if (_isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Updated remotely.'), duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _syncPendingChanges() async {
    setState(() {
      for (var i = 0; i < _tasks.length; i++) {
        if (_pendingQueue.contains(_tasks[i].id)) {
          _tasks[i] = _tasks[i].copyWith(syncStatus: SyncStatus.syncing);
        }
      }
    });

    // Simulate network latency flush
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    setState(() {
      for (var i = 0; i < _tasks.length; i++) {
        if (_pendingQueue.contains(_tasks[i].id)) {
          _tasks[i] = _tasks[i].copyWith(syncStatus: SyncStatus.synced);
        }
      }
      _pendingQueue.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sync complete! All queued mutations uploaded.'),
        backgroundColor: Colors.teal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.cloud_off, color: Color(0xFF2EC4B6)),
            SizedBox(width: 12),
            Text('Day 43: Offline-First & Sync'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Network Simulator Switch
          Card(
            color: _isOnline ? Colors.teal.shade900 : Colors.blueGrey.shade900,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    _isOnline ? Icons.wifi : Icons.wifi_off,
                    color: _isOnline ? Colors.tealAccent : Colors.orangeAccent,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isOnline ? 'Online Mode (Connected)' : 'Offline Mode (Airplane Mode)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isOnline
                              ? 'Writes are immediately synchronized.'
                              : '${_pendingQueue.length} pending mutations queued locally.',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isOnline,
                    onChanged: _toggleNetwork,
                    activeColor: Colors.tealAccent,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Section 2: Input Field for Task
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      decoration: const InputDecoration(
                        hintText: 'Enter new task...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onSubmitted: (_) => _addTask(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Color(0xFF2EC4B6), size: 28),
                    onPressed: _addTask,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Section 3: Task List with Status Pills
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tasks Cache',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (_pendingQueue.isNotEmpty && _isOnline)
                TextButton.icon(
                  onPressed: _syncPendingChanges,
                  icon: const Icon(Icons.sync, size: 16),
                  label: const Text('Force Sync'),
                ),
            ],
          ),
          const SizedBox(height: 8),

          ..._tasks.map((task) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                onTap: () => _toggleTask(task.id),
                leading: Checkbox(
                  value: task.isCompleted,
                  onChanged: (_) => _toggleTask(task.id),
                  activeColor: Colors.teal,
                ),
                title: Text(
                  task.title,
                  style: TextStyle(
                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                    color: task.isCompleted ? Colors.grey : null,
                  ),
                ),
                trailing: _buildSyncPill(task.syncStatus),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSyncPill(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return const Tooltip(
          message: 'Saved remotely',
          child: Chip(
            avatar: Icon(Icons.cloud_done, size: 16, color: Colors.teal),
            label: Text('Synced', style: TextStyle(fontSize: 11, color: Colors.teal)),
            backgroundColor: Color(0xFFE6F4EA),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
        );
      case SyncStatus.pendingSync:
        return const Tooltip(
          message: 'Cached locally - waiting for network',
          child: Chip(
            avatar: Icon(Icons.cloud_upload_outlined, size: 16, color: Colors.orange),
            label: Text('Pending', style: TextStyle(fontSize: 11, color: Colors.orange)),
            backgroundColor: Color(0xFFFEF7E0),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
        );
      case SyncStatus.syncing:
        return const Chip(
          avatar: SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: Text('Syncing...', style: TextStyle(fontSize: 11)),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
        );
      case SyncStatus.error:
        return const Chip(
          avatar: Icon(Icons.error, size: 16, color: Colors.red),
          label: Text('Error', style: TextStyle(fontSize: 11, color: Colors.red)),
          backgroundColor: Color(0xFFFCE8E6),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
        );
    }
  }
}
