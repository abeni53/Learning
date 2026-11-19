import 'package:flutter/material.dart';

// =====================================================================
// DAY 51: GRAPHQL & REAL-TIME WEBSOCKET SUBSCRIPTIONS
// ---------------------------------------------------------------------
// REST APIs often suffer from two major problems:
// 1. Over-fetching: Returning 50 fields when the UI only needs 2.
// 2. Under-fetching: Requiring 3 separate HTTP round trips to populate 1 screen.
//
// GraphQL solves this with a single flexible endpoint:
// - Query: Requesting exact fields ({ user { name, avatar } }).
// - Mutation: Making data modifications (addUser, updateCart).
// - Subscription: Real-time event streams over WebSocket (order updates, live chat).
//
// In this lesson we master:
// - Interactive GraphQL Query & Response Inspector.
// - Real-time subscription streaming simulator.
// - Schema type safety and cache normalization principles.
// =====================================================================

class Day51LessonView extends StatefulWidget {
  const Day51LessonView({super.key});

  @override
  State<Day51LessonView> createState() => _Day51LessonViewState();
}

class _Day51LessonViewState extends State<Day51LessonView> {
  // Query field selection checkboxes
  bool _includeRating = true;
  bool _includeReviews = false;
  bool _includeInventory = true;

  bool _isQuerying = false;
  String _executedQuery = '';
  Map<String, dynamic>? _responseData;

  // Real-time Subscription state
  bool _isSubscriptionActive = false;
  final List<String> _liveEvents = [];
  int _eventCounter = 1;
  dynamic _timer;

  @override
  void initState() {
    super.initState();
    _executeQuery();
  }

  @override
  void dispose() {
    _isSubscriptionActive = false;
    super.dispose();
  }

  void _executeQuery() {
    setState(() => _isQuerying = true);

    // Build the dynamic GraphQL query string
    final fields = ['id', 'title', 'price'];
    if (_includeRating) fields.add('rating { rate, count }');
    if (_includeReviews) fields.add('recentReviews { author, comment }');
    if (_includeInventory) fields.add('stockQuantity');

    final query = '''
query GetProductDetails(\$id: ID!) {
  product(id: \$id) {
    ${fields.join('\n    ')}
  }
}''';

    // Simulate GraphQL server response returning EXACTLY requested fields
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;

      final data = <String, dynamic>{
        'id': 'prod_882',
        'title': 'Ergonomic Mechanical Keyboard',
        'price': 149.99,
      };

      if (_includeRating) {
        data['rating'] = {'rate': 4.8, 'count': 340};
      }
      if (_includeReviews) {
        data['recentReviews'] = [
          {'author': 'Alex M.', 'comment': 'Buttery smooth switches!'},
        ];
      }
      if (_includeInventory) {
        data['stockQuantity'] = 14;
      }

      setState(() {
        _isQuerying = false;
        _executedQuery = query.trim();
        _responseData = {'data': {'product': data}};
      });
    });
  }

  void _toggleSubscription(bool active) {
    setState(() {
      _isSubscriptionActive = active;
      if (active) {
        _liveEvents.insert(0, '⚡ WebSocket Connected to wss://api.store.com/graphql');
      }
    });

    if (active) {
      _simulateIncomingEvent();
    }
  }

  void _simulateIncomingEvent() {
    if (!_isSubscriptionActive) return;

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted || !_isSubscriptionActive) return;

      setState(() {
        _liveEvents.insert(
          0,
          '📦 Subscription event #$_eventCounter: Order #$_eventCounter status -> SHIPPED',
        );
        _eventCounter++;
        if (_liveEvents.length > 5) _liveEvents.removeLast();
      });

      _simulateIncomingEvent();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 51: GraphQL & Subscriptions'),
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
                      Icon(Icons.hub, color: Color(0xFFE535AB)),
                      SizedBox(width: 8),
                      Text(
                        'REST vs GraphQL',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'With GraphQL, the client defines the exact data shape it requires. '
                    'Zero over-fetching saves mobile bandwidth and battery life on 4G/5G connections.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Interactive Field Selector & Query Generator
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Customize GraphQL Request Payload', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 6),
                  const Text('Select which fields to request from the server schema:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    title: const Text('Include Rating (nested object)'),
                    value: _includeRating,
                    activeColor: const Color(0xFFE535AB),
                    dense: true,
                    onChanged: (val) {
                      setState(() => _includeRating = val ?? false);
                      _executeQuery();
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('Include Recent Reviews (nested list)'),
                    value: _includeReviews,
                    activeColor: const Color(0xFFE535AB),
                    dense: true,
                    onChanged: (val) {
                      setState(() => _includeReviews = val ?? false);
                      _executeQuery();
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('Include Live Inventory Stock'),
                    value: _includeInventory,
                    activeColor: const Color(0xFFE535AB),
                    dense: true,
                    onChanged: (val) {
                      setState(() => _includeInventory = val ?? false);
                      _executeQuery();
                    },
                  ),
                  const Divider(height: 24),

                  // Side by side query & response preview
                  if (_isQuerying)
                    const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                  else ...[
                    const Text('Generated GraphQL Query:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade900,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _executedQuery,
                        style: const TextStyle(fontFamily: 'monospace', color: Colors.greenAccent, fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Exact JSON Response:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _responseData.toString(),
                        style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFE535AB), fontSize: 11),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: WebSocket Subscriptions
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
                      const Text('GraphQL Subscriptions (WebSockets)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Switch(
                        value: _isSubscriptionActive,
                        activeColor: const Color(0xFFE535AB),
                        onChanged: _toggleSubscription,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isSubscriptionActive
                        ? '🟢 Listening to live subscription mutations...'
                        : '🔴 Subscription disconnected.',
                    style: TextStyle(fontSize: 12, color: _isSubscriptionActive ? Colors.teal : Colors.grey),
                  ),
                  if (_liveEvents.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ..._liveEvents.map((evt) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            evt,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.blueGrey),
                          ),
                        )),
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
