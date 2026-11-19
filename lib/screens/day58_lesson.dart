import 'package:flutter/material.dart';

// =====================================================================
// DAY 58: PUSH NOTIFICATIONS (FCM / APNS ARCHITECTURE & DEEP LINKING)
// ---------------------------------------------------------------------
// Push notifications bridge cloud events with client devices.
//
// Key Concepts:
// 1. Device Token Lifecycle:
//    - App requests APNs (iOS) / FCM (Android) device registration token.
//    - Token is sent to backend server and bound to the user's account.
// 2. The 3 App Execution States:
//    - Foreground: App is open and active on screen.
//      `FirebaseMessaging.onMessage` stream fires; OS banner is suppressed,
//      so app must show in-app banner/dialog.
//    - Background: App is paused in multitasking tray.
//      `FirebaseMessaging.onMessageOpenedApp` stream fires upon user tap.
//    - Terminated / Killed: App process is dead.
//      `FirebaseMessaging.instance.getInitialMessage()` returns the launch payload.
// 3. Payload Types:
//    - Notification Message: Has `notification: {title, body}` (OS renders tray).
//    - Data-Only / Silent Message: Has `data: {...}` with `content-available: 1`.
//      Wakes headless background isolate to refresh local cache without ringing.
// 4. Intent & Deep Linking:
//    - Routing user directly to target screen via payload metadata (e.g. route, id).
// =====================================================================

enum NotificationAppState {
  foreground,
  background,
  terminated,
}

class PushMessageTemplate {
  final String id;
  final String title;
  final String body;
  final Map<String, String> data;
  final bool isSilent;
  final IconData icon;

  const PushMessageTemplate({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.isSilent,
    required this.icon,
  });
}

class Day58LessonView extends StatefulWidget {
  const Day58LessonView({super.key});

  @override
  State<Day58LessonView> createState() => _Day58LessonViewState();
}

class _Day58LessonViewState extends State<Day58LessonView> {
  NotificationAppState _currentAppState = NotificationAppState.foreground;

  final String _mockDeviceToken = 'fcm_tok_8f9a2b7c4d1e_prod_apns_v2_9941a8';
  bool _tokenCopied = false;

  final List<PushMessageTemplate> _templates = const [
    PushMessageTemplate(
      id: 'order_shipped',
      title: '📦 Order Out for Delivery!',
      body: 'Your package #ORD-9842 is with the courier and arrives today by 5 PM.',
      data: {'route': '/orders/9842', 'trackingId': 'TRK-22104'},
      isSilent: false,
      icon: Icons.local_shipping,
    ),
    PushMessageTemplate(
      id: 'price_drop',
      title: '🏷️ Flash Sale Price Drop',
      body: 'Sony WH-1000XM5 headphones on your wishlist dropped by 25%!',
      data: {'route': '/products/sony-xm5', 'discount': '25%'},
      isSilent: false,
      icon: Icons.local_offer,
    ),
    PushMessageTemplate(
      id: 'silent_sync',
      title: '⚡ Silent Cache Refresh',
      body: 'Data-only push: Background sync of pricing catalog.',
      data: {'action': 'CATALOG_DELTA_SYNC', 'content-available': '1'},
      isSilent: true,
      icon: Icons.sync,
    ),
  ];

  late String _selectedTemplateId;

  // Active notification HUD state
  PushMessageTemplate? _activeDeliveredNotification;
  String _deepLinkNavResult = 'No navigation event triggered';

  @override
  void initState() {
    super.initState();
    _selectedTemplateId = _templates.first.id;
  }

  void _dispatchNotification() {
    final template = _templates.firstWhere((t) => t.id == _selectedTemplateId);

    setState(() {
      _activeDeliveredNotification = template;
      if (template.isSilent) {
        _deepLinkNavResult = 'Silent background sync executed. No UI banner shown.';
      } else {
        switch (_currentAppState) {
          case NotificationAppState.foreground:
            _deepLinkNavResult = 'Received via onMessage stream. In-App HUD displayed.';
            break;
          case NotificationAppState.background:
            _deepLinkNavResult = 'System Tray Notification posted. Awaiting user tap to resume.';
            break;
          case NotificationAppState.terminated:
            _deepLinkNavResult = 'Cold start launch pending via getInitialMessage().';
            break;
        }
      }
    });
  }

  void _handleNotificationTap(PushMessageTemplate template) {
    setState(() {
      final route = template.data['route'] ?? 'N/A';
      _deepLinkNavResult = 'Routed via GoRouter: Navigated to "$route" with payload: ${template.data}';
      _activeDeliveredNotification = null;
    });
  }

  void _dismissNotification() {
    setState(() {
      _activeDeliveredNotification = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeTemplate = _templates.firstWhere((t) => t.id == _selectedTemplateId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 58: Push Notifications & FCM'),
        backgroundColor: const Color(0xFFE65100),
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
                      Icon(Icons.notifications_active, color: Color(0xFFFF9F43)),
                      SizedBox(width: 8),
                      Text(
                        'Push Notification Lifecycle',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Push notifications behave completely differently depending on whether your app is '
                    'in the Foreground (active), Background (minimized), or Terminated (swiped away). '
                    'Handling all 3 states seamlessly with deep link routing is a signature competency '
                    'of senior Flutter engineers.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Device Registration Token Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.vpn_key_outlined, size: 20, color: Color(0xFFE65100)),
                      SizedBox(width: 8),
                      Text(
                        'FCM / APNs Device Registration Token',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _mockDeviceToken,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.blueGrey),
                          ),
                        ),
                        IconButton(
                          key: const Key('copy_token_button'),
                          icon: Icon(_tokenCopied ? Icons.check : Icons.copy, size: 18, color: Colors.green),
                          onPressed: () {
                            setState(() => _tokenCopied = true);
                          },
                        ),
                      ],
                    ),
                  ),
                  if (_tokenCopied)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text('Device token copied to clipboard!', style: TextStyle(color: Colors.green, fontSize: 11)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // App State Selector
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Simulated App Execution State',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select which state the app is currently running in:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<NotificationAppState>(
                    segments: const [
                      ButtonSegment(
                        value: NotificationAppState.foreground,
                        label: Text('Foreground'),
                        icon: Icon(Icons.phone_android),
                      ),
                      ButtonSegment(
                        value: NotificationAppState.background,
                        label: Text('Background'),
                        icon: Icon(Icons.motion_photos_pause),
                      ),
                      ButtonSegment(
                        value: NotificationAppState.terminated,
                        label: Text('Terminated'),
                        icon: Icon(Icons.power_settings_new),
                      ),
                    ],
                    selected: {_currentAppState},
                    onSelectionChanged: (newSelection) {
                      setState(() {
                        _currentAppState = newSelection.first;
                        _activeDeliveredNotification = null;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildStateExplanation(_currentAppState),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Push Payload Template Selector
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Cloud Message Payload',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  ..._templates.map((template) {
                    final isSelected = template.id == _selectedTemplateId;
                    return Card(
                      key: Key('template_card_${template.id}'),
                      color: isSelected ? const Color(0xFFE65100).withValues(alpha: 0.08) : Colors.grey.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFFE65100) : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE65100).withValues(alpha: 0.15),
                          child: Icon(template.icon, color: const Color(0xFFE65100)),
                        ),
                        title: Text(template.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('${template.body}\nData: ${template.data}', style: const TextStyle(fontSize: 11)),
                        onTap: () {
                          setState(() {
                            _selectedTemplateId = template.id;
                            _activeDeliveredNotification = null;
                          });
                        },
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    key: const Key('dispatch_push_button'),
                    onPressed: _dispatchNotification,
                    icon: const Icon(Icons.send_rounded),
                    label: Text('Send Push to Device (${activeTemplate.isSilent ? "Silent" : "Alert"})'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE65100),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Live Notification Simulation Presentation
          if (_activeDeliveredNotification != null && !_activeDeliveredNotification!.isSilent) ...[
            Card(
              elevation: 4,
              color: const Color(0xFF2C3E50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.notifications_active, color: Colors.amber, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _currentAppState == NotificationAppState.foreground
                              ? 'In-App Foreground Heads-Up Banner'
                              : 'System Notification Tray (Simulated Lock Screen)',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white70, size: 18),
                          onPressed: _dismissNotification,
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white24),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(_activeDeliveredNotification!.icon, color: Colors.white),
                      ),
                      title: Text(
                        _activeDeliveredNotification!.title,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      subtitle: Text(
                        _activeDeliveredNotification!.body,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      key: const Key('tap_notification_action'),
                      onPressed: () => _handleNotificationTap(_activeDeliveredNotification!),
                      icon: const Icon(Icons.touch_app, size: 18),
                      label: Text(
                        _currentAppState == NotificationAppState.foreground
                            ? 'Tap to View In-App'
                            : 'Tap System Notification (Triggers Deep Link)',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9F43),
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 38),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Router Navigation Action Log
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.alt_route, color: Color(0xFF0984E3)),
                      SizedBox(width: 8),
                      Text(
                        'Deep Link Router Dispatch Log',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Text(
                      _deepLinkNavResult,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFF0C2461), height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Code Architecture Recipe Card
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
                        'Full 3-State Push Notification Wiring',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '// 1. Terminated Launch State:\n'
                    'final initialMsg = await FirebaseMessaging.instance.getInitialMessage();\n'
                    'if (initialMsg != null) handleDeepLink(initialMsg.data);\n\n'
                    '// 2. Background Tap State:\n'
                    'FirebaseMessaging.onMessageOpenedApp.listen((msg) {\n'
                    '  handleDeepLink(msg.data);\n'
                    '});\n\n'
                    '// 3. Foreground In-App State:\n'
                    'FirebaseMessaging.onMessage.listen((msg) {\n'
                    '  showInAppCustomBanner(msg.notification?.title, msg.data);\n'
                    '});\n\n'
                    '// 4. Headless Silent Push Handler:\n'
                    '@pragma(\'vm:entry-point\')\n'
                    'Future<void> firebaseMessagingBackgroundHandler(RemoteMessage msg) async {\n'
                    '  if (msg.data[\'content-available\'] == \'1\') {\n'
                    '    await SyncRepository.refresh();\n'
                    '  }\n'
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

  Widget _buildStateExplanation(NotificationAppState state) {
    String text;
    Color color;

    switch (state) {
      case NotificationAppState.foreground:
        text = 'Foreground: App is active. System tray banner is suppressed by OS. App must display custom UI.';
        color = Colors.teal;
        break;
      case NotificationAppState.background:
        text = 'Background: App minimized. OS renders system banner. Tapping executes onMessageOpenedApp.';
        color = Colors.orange;
        break;
      case NotificationAppState.terminated:
        text = 'Terminated: App dead. Tapping notification launches app from scratch via getInitialMessage().';
        color = Colors.purple;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
