import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Day25LessonView extends StatelessWidget {
  const Day25LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 25: Advanced Routing'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'GoRouter & Deep Linking 🔗',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
            const SizedBox(height: 16),
            const Text(
              'Traditional Navigator.push() works fine for simple apps, but it breaks down on the Web (no URL updates) '
              'and makes it impossible to open the app from a link (Deep Linking) like myapp://product/123.\n\n'
              'GoRouter is the official routing package that solves this! Below is a fully functioning "Mini App" '
              'running inside this screen using its own GoRouter instance.',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.indigo, width: 4),
                  ),
                  // We launch a mini-app right here!
                  child: const _MiniRouterApp(),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------------
// THE MINI APP (Demonstrating GoRouter)
// ------------------------------------------------------------------------
class _MiniRouterApp extends StatefulWidget {
  const _MiniRouterApp();

  @override
  State<_MiniRouterApp> createState() => _MiniRouterAppState();
}

class _MiniRouterAppState extends State<_MiniRouterApp> {
  // 1. Define the Router configuration
  late final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const _HomeScreen(),
        routes: [
          // Nested route: /profile
          GoRoute(
            path: 'profile',
            builder: (context, state) => const _ProfileScreen(),
          ),
          // Route with a Path Parameter: /product/123
          GoRoute(
            path: 'product/:id',
            builder: (context, state) {
              // Extract the ID from the URL!
              final id = state.pathParameters['id']!;
              // Extract a Query Parameter (e.g., ?sale=true)
              final isSale = state.uri.queryParameters['sale'] == 'true';
              
              return _ProductDetailsScreen(id: id, isSale: isSale);
            },
          ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: ThemeData(primarySwatch: Colors.indigo),
    );
  }
}

// ------------------------------------------------------------------------
// ROUTE SCREENS
// ------------------------------------------------------------------------
class _HomeScreen extends StatelessWidget {
  const _HomeScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🏠 Mini App Home')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              // .go() replaces the stack (Good for Web URLs)
              onPressed: () => context.go('/profile'), 
              child: const Text('context.go("/profile")'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              // Navigating with path parameters
              onPressed: () => context.go('/product/8899'), 
              child: const Text('View Product #8899'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              // Navigating with query parameters
              onPressed: () => context.go('/product/8899?sale=true'), 
              child: const Text('View Product (ON SALE)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('👤 Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          // Pop to go back!
          onPressed: () => context.pop(),
        ),
      ),
      body: const Center(child: Text('User Profile Page')),
    );
  }
}

class _ProductDetailsScreen extends StatelessWidget {
  final String id;
  final bool isSale;
  
  const _ProductDetailsScreen({required this.id, required this.isSale});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📦 Product Details'),
        backgroundColor: isSale ? Colors.redAccent : Colors.indigo,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Product ID extracted from URL:', style: Theme.of(context).textTheme.titleMedium),
            Text(id, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
            if (isSale) ...[
              const SizedBox(height: 24),
              const Text('🔥 FLASH SALE ACTIVE!', style: TextStyle(color: Colors.red, fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Extracted from ?sale=true query param')
            ]
          ],
        ),
      ),
    );
  }
}
