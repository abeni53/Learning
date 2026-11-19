import 'package:flutter/material.dart';

// =====================================================================
// DAY 49: DEEP LINKING, APP LINKS & QUERY PARAMETER ROUTING
// ---------------------------------------------------------------------
// Professional applications must support opening directly into specific
// screens from external sources:
//
// 1. Universal / App Links: `https://myawesomeapp.com/products/42?promo=BLACKFRIDAY`
// 2. Custom URL Schemes: `myapp://checkout?coupon=SAVE20`
// 3. Query Parameter Parsing: Extracting filters, tabs, tracking tokens.
// 4. Fallback Handling: Gracefully redirecting malformed or invalid URLs
//    without crashing the user's session.
//
// In this lesson we explore:
// - Interactive URL parser & deep link simulator.
// - Route parsing with Uri.parse, queryParameters, and pathSegments.
// - Deep link security & route payload validation.
// =====================================================================

class ParsedRouteResult {
  final String path;
  final String? resourceId;
  final Map<String, String> queryParameters;
  final bool isValid;
  final String destinationName;

  const ParsedRouteResult({
    required this.path,
    this.resourceId,
    required this.queryParameters,
    required this.isValid,
    required this.destinationName,
  });
}

class Day49LessonView extends StatefulWidget {
  const Day49LessonView({super.key});

  @override
  State<Day49LessonView> createState() => _Day49LessonViewState();
}

class _Day49LessonViewState extends State<Day49LessonView> {
  final TextEditingController _urlController = TextEditingController(
    text: 'https://store.app/products/104?discount=FLASH50&source=email',
  );

  ParsedRouteResult? _parsedResult;

  @override
  void initState() {
    super.initState();
    _handleDeepLink(_urlController.text);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _handleDeepLink(String rawUrl) {
    try {
      final uri = Uri.parse(rawUrl);
      final host = uri.host;
      final segments = uri.pathSegments;

      String dest = 'Unknown Route (404 Fallback)';
      String? id;
      bool valid = false;

      if (host == 'cart' || (segments.isNotEmpty && segments[0] == 'cart')) {
        dest = 'Shopping Cart & Checkout';
        valid = true;
      } else if (segments.isEmpty || (segments.length == 1 && segments[0].isEmpty)) {
        dest = 'Home Storefront';
        valid = true;
      } else if (segments[0] == 'products') {
        if (segments.length >= 2) {
          id = segments[1];
          dest = 'Product Details Screen (ID: $id)';
        } else {
          dest = 'Products Catalog Filter';
        }
        valid = true;
      } else if (segments[0] == 'cart') {
        dest = 'Shopping Cart & Checkout';
        valid = true;
      } else if (segments[0] == 'profile') {
        dest = 'User Settings & Account';
        valid = true;
      }

      setState(() {
        _parsedResult = ParsedRouteResult(
          path: uri.path,
          resourceId: id,
          queryParameters: uri.queryParameters,
          isValid: valid,
          destinationName: dest,
        );
      });
    } catch (_) {
      setState(() {
        _parsedResult = const ParsedRouteResult(
          path: 'Invalid URL',
          queryParameters: {},
          isValid: false,
          destinationName: 'Malformed URI Error',
        );
      });
    }
  }

  void _setPreset(String url) {
    _urlController.text = url;
    _handleDeepLink(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 49: Deep Linking'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Concept banner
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
                      Icon(Icons.alt_route, color: Color(0xFF74B9FF)),
                      SizedBox(width: 8),
                      Text(
                        'Universal Links & Scheme Dispatching',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'When a user taps an email promo, a push notification, or an SMS link, '
                    'your app parses the incoming URI to route directly to a product, '
                    'apply referral coupon query params, or gracefully fallback.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Deep Link Input
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Simulate Incoming Deep Link URL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _urlController,
                    decoration: InputDecoration(
                      hintText: 'Enter URL scheme or HTTPS link...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: () => _handleDeepLink(_urlController.text),
                      ),
                    ),
                    onSubmitted: _handleDeepLink,
                  ),
                  const SizedBox(height: 12),
                  const Text('Quick Test Presets:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('Product Detail'),
                        onPressed: () => _setPreset('https://store.app/products/89?coupon=SAVE20'),
                      ),
                      ActionChip(
                        label: const Text('Cart Screen'),
                        onPressed: () => _setPreset('storeapp://cart?checkout=true'),
                      ),
                      ActionChip(
                        label: const Text('Invalid Route (404)'),
                        onPressed: () => _setPreset('https://store.app/secret-admin-panel'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Deep Link Routing Dispatch Result
          if (_parsedResult != null)
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: _parsedResult!.isValid ? const Color(0xFFEBF5FB) : const Color(0xFFFDEDEC),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _parsedResult!.isValid ? Icons.check_circle : Icons.error_outline,
                          color: _parsedResult!.isValid ? Colors.blueAccent : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _parsedResult!.destinationName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _parsedResult!.isValid ? Colors.blue.shade900 : Colors.red.shade900,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text('Extracted Path: ${_parsedResult!.path}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (_parsedResult!.resourceId != null) ...[
                      const SizedBox(height: 4),
                      Text('Resource ID: ${_parsedResult!.resourceId}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                    const SizedBox(height: 10),
                    const Text('Query Parameters:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    if (_parsedResult!.queryParameters.isEmpty)
                      const Text('(None)', style: TextStyle(color: Colors.grey, fontSize: 12))
                    else
                      ..._parsedResult!.queryParameters.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('='),
                              const SizedBox(width: 8),
                              Text(
                                entry.value,
                                style: const TextStyle(fontFamily: 'monospace', color: Colors.blueAccent, fontSize: 12),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
