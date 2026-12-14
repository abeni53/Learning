import 'package:flutter/material.dart';

class Day86LessonView extends StatefulWidget {
  const Day86LessonView({super.key});
  @override
  State<Day86LessonView> createState() => _Day86LessonViewState();
}

class _Day86LessonViewState extends State<Day86LessonView> {
  int _selectedProduct = 0;
  int _selectedRule = 0;

  static const _products = [
    'Consumable',
    'Non-Consumable',
    'Subscription',
    'Grace Period',
  ];
  static const _productDescs = [
    'Example: 500 Gems or 10 AI Credits.\nFlow: Purchase → verify receipt on backend → credit balance → call completePurchase() (consumes item so it can be bought again).',
    'Example: Lifetime Pro Unlock or Remove Ads.\nFlow: Purchase once → tied to Apple ID / Google account → must be recoverable via Restore Purchases on new devices.',
    'Example: Monthly/Annual Pro Plan with 7-day free trial.\nFlow: Backend listens to App Store Server Notifications / Play RTDN webhooks to grant or revoke entitlements.',
    'State: Renewal payment failed, but store grants 7–16 days of Billing Grace Period.\nUX: Keep Pro features active and show a non-blocking "Update payment method" banner.',
  ];

  static const _rules = [
    'Apple App Store',
    'Google Play Billing',
    'Receipt Validation',
  ];
  static const _ruleDescs = [
    '• Mandatory "Restore Purchases" button on paywall/settings.\n'
    '• Clearly display subscription price, renewal period & cancel terms.\n'
    '• Digital goods unlocked in-app MUST use StoreKit (no external Stripe links unless exempted).',
    '• Acknowledge/complete every purchase within 3 days, or Google Play auto-refunds the user!\n'
    '• Handle `PurchaseStatus.pending` for cash/carrier billing.',
    '• Never trust `PurchaseStatus.purchased` on-device alone.\n'
    '• Send `serverVerificationData` to your backend (or RevenueCat) to verify with Apple/Google APIs before unlocking.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 86 · In-App Purchases')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '💳 In-App Purchases & Subscriptions',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Product types: Consumable, Non-Consumable, Auto-Renewing Subscription\n'
                    '• Subscribe to InAppPurchase.instance.purchaseStream at app startup\n'
                    '• Verify receipts server-side (or via RevenueCat) before granting access\n'
                    '• Always call completePurchase() so stores do not auto-refund\n'
                    '• Include a Restore Purchases button for App Store review compliance',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🛒 Product & Entitlement Simulator',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_products.length, (i) {
                      final selected = i == _selectedProduct;
                      return ChoiceChip(
                        label: Text(_products[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedProduct = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _productDescs[_selectedProduct],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📜 Store Compliance & Verification',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_rules.length, (i) {
                      final selected = i == _selectedRule;
                      return ChoiceChip(
                        label: Text(_rules[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF00B894),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedRule = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _ruleDescs[_selectedRule],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Purchase Stream Listener',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'Future<void> _onPurchases(List<PurchaseDetails> list) async {\n'
                    '  for (final p in list) {\n'
                    '    if (p.status == PurchaseStatus.purchased ||\n'
                    '        p.status == PurchaseStatus.restored) {\n'
                    '      final ok = await api.verifyReceipt(p.verificationData);\n'
                    '      if (ok) grantEntitlement(p.productID);\n'
                    '    }\n'
                    '    if (p.pendingCompletePurchase) {\n'
                    '      await InAppPurchase.instance.completePurchase(p);\n'
                    '    }\n'
                    '  }\n'
                    '}',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.greenAccent,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
