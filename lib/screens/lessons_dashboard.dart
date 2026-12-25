import 'package:flutter/material.dart';
import 'day1_lesson.dart';
import 'day2_lesson.dart';
import 'day3_lesson.dart';
import 'day4_lesson.dart';
import 'day5_lesson.dart';
import 'day6_lesson.dart';
import 'day7_lesson.dart';
import 'day8_lesson.dart';
import 'day9_lesson.dart';
import 'day10_lesson.dart';
import 'day11_lesson.dart';
import 'day12_lesson.dart';
import 'day13_lesson.dart';
import 'day14_lesson.dart';
import 'day15_lesson.dart';
import 'day16_lesson.dart';
import 'day17_lesson.dart';
import 'day18_lesson.dart';
import '../features/random_quote/presentation/screens/day19_lesson.dart';
import 'day20_lesson.dart';
import 'day21_lesson.dart';
import 'day22_lesson.dart';
import 'day23_lesson.dart';
import 'day24_lesson.dart';
import 'day25_lesson.dart';
import 'day26_lesson.dart';
import 'day27_lesson.dart';
import 'day28_lesson.dart';
import 'day29_lesson.dart';
import 'day30_lesson.dart';
import 'day31_lesson.dart';
import 'day32_lesson.dart';
import 'day33_lesson.dart';
import 'day34_lesson.dart';
import 'day35_lesson.dart';
import 'day36_lesson.dart';
import 'day37_lesson.dart';
import 'day38_lesson.dart';
import 'day39_lesson.dart';
import 'day40_lesson.dart';
import 'day41_lesson.dart';
import 'day42_lesson.dart';
import 'day43_lesson.dart';
import 'day44_lesson.dart';
import 'day45_lesson.dart';
import 'day46_lesson.dart';
import 'day47_lesson.dart';
import 'day48_lesson.dart';
import 'day49_lesson.dart';
import 'day50_lesson.dart';
import 'day51_lesson.dart';
import 'day52_lesson.dart';
import 'day53_lesson.dart';
import 'day54_lesson.dart';
import 'day55_lesson.dart';
import 'day56_lesson.dart';
import 'day57_lesson.dart';
import 'day58_lesson.dart';
import 'day59_lesson.dart';
import 'day60_lesson.dart';
import 'day61_lesson.dart';
import 'day62_lesson.dart';
import 'day63_lesson.dart';
import 'day64_lesson.dart';
import 'day65_lesson.dart';
import 'day66_lesson.dart';
import 'day67_lesson.dart';
import 'day68_lesson.dart';
import 'day69_lesson.dart';
import 'day70_lesson.dart';
import 'day71_lesson.dart';
import 'day72_lesson.dart';
import 'day73_lesson.dart';
import 'day74_lesson.dart';
import 'day75_lesson.dart';
import 'day76_lesson.dart';
import 'day77_lesson.dart';
import 'day78_lesson.dart';
import 'day79_lesson.dart';
import 'day80_lesson.dart';
import 'day81_lesson.dart';
import 'day82_lesson.dart';
import 'day83_lesson.dart';
import 'day84_lesson.dart';
import 'day85_lesson.dart';
import 'day86_lesson.dart';
import 'day87_lesson.dart';
import 'day88_lesson.dart';

class LessonsDashboard extends StatelessWidget {
  const LessonsDashboard({super.key});

  List<Map<String, dynamic>> get lessons => [
    {
      'day': 'Day 1',
      'title': 'Dart Core & Null Safety',
      'description':
          'Master variables, collections, null-safety, and basic classes.',
      'icon': Icons.looks_one,
      'color': Colors.blue,
      'screen': Day1LessonView(),
    },
    {
      'day': 'Day 2',
      'title': 'Advanced OOP & Async',
      'description':
          'Interfaces, mixins, async/await Futures, and real-time Streams.',
      'icon': Icons.flash_on,
      'color': Colors.teal,
      'screen': Day2LessonView(),
    },
    {
      'day': 'Day 3',
      'title': 'Flutter Layouts & UI Tree',
      'description':
          'Building custom screens with Column, Row, Container, Stack, and Expanded.',
      'icon': Icons.widgets,
      'color': Colors.orange,
      'screen': Day3LessonView(),
    },
    {
      'day': 'Day 4',
      'title': 'Lists, Grids & Performance',
      'description':
          'Lazy-loading with ListView.builder, GridView.builder, and Dismissible lists.',
      'icon': Icons.view_list,
      'color': Colors.purple,
      'screen': Day4LessonView(),
    },
    {
      'day': 'Day 5',
      'title': 'Forms & User Validation',
      'description':
          'Working with TextEditingController, form states, and Regex email validations.',
      'icon': Icons.assignment_outlined,
      'color': Colors.green,
      'screen': Day5LessonView(),
    },
    {
      'day': 'Day 6',
      'title': 'Navigation & Routing',
      'description':
          'Moving between screens using Navigator.push and Navigator.pop.',
      'icon': Icons.route,
      'color': Colors.indigo,
      'screen': Day6LessonView(),
    },
    {
      'day': 'Day 7',
      'title': 'Implicit Animations',
      'description':
          'Bring UI to life with AnimatedContainer, AnimatedOpacity & CrossFade.',
      'icon': Icons.animation,
      'color': Colors.pink,
      'screen': const Day7LessonView(),
    },
    {
      'day': 'Day 8',
      'title': 'State Management Basics',
      'description':
          'Beyond setState: Optimizing rebuilds using ValueNotifier and ValueListenableBuilder.',
      'icon': Icons.account_tree,
      'color': Colors.cyan,
      'screen': const Day8LessonView(),
    },
    {
      'day': 'Day 9',
      'title': 'REST APIs & JSON',
      'description':
          'Fetch live internet data, parse JSON, and handle loading states with FutureBuilder.',
      'icon': Icons.wifi,
      'color': Colors.blueAccent,
      'screen': const Day9LessonView(),
    },
    {
      'day': 'Day 10',
      'title': 'Riverpod State Management',
      'description':
          'Manage global state across multiple screens using flutter_riverpod.',
      'icon': Icons.waves,
      'color': Colors.indigo,
      'screen': const Day10LessonView(),
    },
    {
      'day': 'Day 11',
      'title': 'Riverpod & APIs',
      'description':
          'Use FutureProvider to automatically handle API Loading, Success, and Error states.',
      'icon': Icons.cloud_sync,
      'color': Colors.deepPurple,
      'screen': const Day11LessonView(),
    },
    {
      'day': 'Day 12',
      'title': 'APIs & Lists',
      'description':
          'Fetch an array of JSON objects and render them beautifully using ListView.builder.',
      'icon': Icons.list_alt,
      'color': Colors.deepOrange,
      'screen': const Day12LessonView(),
    },
    {
      'day': 'Day 13',
      'title': 'JSON to Dart Models',
      'description':
          'Stop using raw Maps! Convert API data into strict, type-safe Dart classes using fromJson.',
      'icon': Icons.data_object,
      'color': Colors.teal,
      'screen': const Day13LessonView(),
    },
    {
      'day': 'Day 14',
      'title': 'POST Requests',
      'description':
          'Learn how to SEND data to a server (create posts, log in) using http.post().',
      'icon': Icons.upload,
      'color': Colors.pink,
      'screen': const Day14LessonView(),
    },
    {
      'day': 'Day 15',
      'title': 'The Dio Package',
      'description':
          'Master the industry-standard HTTP client. Automatic JSON parsing, Base URLs, and Timeouts!',
      'icon': Icons.rocket_launch,
      'color': Colors.blue,
      'screen': const Day15LessonView(),
    },
    {
      'day': 'Day 16',
      'title': 'Firebase Auth',
      'description':
          'Register, Login, and authenticate users in the cloud using Google Firebase!',
      'icon': Icons.local_fire_department,
      'color': Colors.orange,
      'screen': const Day16LessonView(),
    },
    {
      'day': 'Day 17',
      'title': 'Local Storage',
      'description':
          'Save data directly to the device memory using SharedPreferences so it survives app restarts!',
      'icon': Icons.save,
      'color': Colors.lightGreen,
      'screen': const Day17LessonView(),
    },
    {
      'day': 'Day 18',
      'title': 'Cloud Firestore',
      'description':
          'Connect your app to a real-time Cloud Database. Data instantly syncs across all devices!',
      'icon': Icons.cloud_upload,
      'color': Colors.orange,
      'screen': const Day18LessonView(),
    },
    {
      'day': 'Day 19',
      'title': 'Clean Architecture',
      'description':
          'Organize your app like a pro! Learn the Domain, Data, and Presentation layer split.',
      'icon': Icons.architecture,
      'color': Colors.purple,
      'screen': const Day19LessonView(),
    },
    {
      'day': 'Day 20',
      'title': 'Dependency Injection',
      'description':
          'Use get_it to instantly access your Databases and APIs from anywhere in the app.',
      'icon': Icons.hub,
      'color': Colors.cyan,
      'screen': const Day20LessonView(),
    },
    {
      'day': 'Day 21',
      'title': 'Software Testing',
      'description':
          'Write Unit Tests and Widget Tests to prove your code works before shipping it!',
      'icon': Icons.bug_report,
      'color': Colors.red,
      'screen': const Day21LessonView(),
    },
    {
      'day': 'Day 22',
      'title': 'REST API Masterclass',
      'description': 'Dio Interceptors & Global Error Handling.',
      'icon': Icons.network_check,
      'color': Colors.deepPurple,
      'screen': const Day22LessonView(),
    },
    {
      'day': 'Day 23',
      'title': 'Advanced JSON & Freezed',
      'description':
          'Use Code Generation to automatically write fromJson, toJson, and copyWith.',
      'icon': Icons.code,
      'color': Colors.teal,
      'screen': const Day23LessonView(),
    },
    {
      'day': 'Day 24',
      'title': 'BLoC & Cubit Basics',
      'description':
          'The Enterprise Standard for State Management. Clean, predictable, and scalable.',
      'icon': Icons.account_tree_outlined,
      'color': Colors.blueAccent,
      'screen': const Day24LessonView(),
    },
    {
      'day': 'Day 25',
      'title': 'Advanced Routing',
      'description':
          'GoRouter, URL Path Parameters, Query Parameters, and Deep Linking.',
      'icon': Icons.link,
      'color': Colors.indigo,
      'screen': const Day25LessonView(),
    },
    {
      'day': 'Day 26',
      'title': 'Advanced Slivers',
      'description':
          'CustomScrollViews, Collapsing Headers, and combining Grids with Lists!',
      'icon': Icons.view_day,
      'color': Colors.deepPurpleAccent,
      'screen': const Day26LessonView(),
    },
    {
      'day': 'Day 27',
      'title': 'Hive Local Database',
      'description':
          'High-performance NoSQL database for offline-first apps and caching.',
      'icon': Icons.storage,
      'color': Colors.amber,
      'screen': const Day27LessonView(),
    },
    {
      'day': 'Day 28',
      'title': 'WebSockets & Real-time Chat',
      'description':
          'Keep a live two-way connection open with a server. Crucial for Chat Apps!',
      'icon': Icons.chat_bubble_outline,
      'color': Colors.pinkAccent,
      'screen': const Day28LessonView(),
    },
    {
      'day': 'Day 29',
      'title': 'Responsive & Adaptive Layouts',
      'description':
          'LayoutBuilder, MediaQuery, breakpoints, and swapping NavigationBar for NavigationRail.',
      'icon': Icons.devices,
      'color': Colors.cyan,
      'screen': const Day29LessonView(),
    },
    {
      'day': 'Day 30',
      'title': 'Explicit Animations',
      'description':
          'AnimationController, Tween, Curves, staggered Intervals, and Hero route transitions.',
      'icon': Icons.movie_filter,
      'color': Colors.pinkAccent,
      'screen': const Day30LessonView(),
    },
    {
      'day': 'Day 31',
      'title': 'Notifier & AsyncNotifier',
      'description':
          'Modern Riverpod: Notifier, AsyncNotifier, AsyncValue.guard, and real error UI with retry.',
      'icon': Icons.water_drop,
      'color': Colors.lightBlue,
      'screen': const Day31LessonView(),
    },
    {
      'day': 'Day 32',
      'title': 'Error Handling Architecture',
      'description':
          'Sealed Failure types, an exception mapper, the Result pattern, and one shared error widget.',
      'icon': Icons.report_problem_outlined,
      'color': Colors.redAccent,
      'screen': const Day32LessonView(),
    },
    {
      'day': 'Day 33',
      'title': 'Testing with Mocks',
      'description':
          'mocktail, overriding providers with ProviderContainer, and widget tests that never hit the network.',
      'icon': Icons.science_outlined,
      'color': Colors.green,
      'screen': const Day33LessonView(),
    },
    {
      'day': 'Day 34',
      'title': 'Cubit & Golden Tests',
      'description':
          'blocTest state sequences, seed/act/expect/verify, and pixel snapshots with matchesGoldenFile.',
      'icon': Icons.verified_user_outlined,
      'color': Colors.blueAccent,
      'screen': const Day34LessonView(),
    },
    {
      'day': 'Day 35',
      'title': 'Persisting App State',
      'description':
          'Hive + Riverpod done properly: open before runApp, a repository seam, optimistic updates with rollback.',
      'icon': Icons.save_as_outlined,
      'color': Colors.amber,
      'screen': const Day35LessonView(),
    },
    {
      'day': 'Day 36',
      'title': 'Keys & the Three Trees',
      'description':
          'Widget vs Element vs RenderObject, what BuildContext really is, and exactly when you need keys.',
      'icon': Icons.account_tree_outlined,
      'color': Colors.teal,
      'screen': const Day36LessonView(),
    },
    {
      'day': 'Day 37',
      'title': 'Pagination & Infinite Scroll',
      'description':
          'Load pages on scroll, guard duplicate requests, keep data when page 5 fails, and drop stale responses.',
      'icon': Icons.all_inclusive,
      'color': Colors.deepOrange,
      'screen': const Day37LessonView(),
    },
    {
      'day': 'Day 38',
      'title': 'Secure Tokens & Auto Refresh',
      'description':
          'Store tokens safely, refresh expired ones in an interceptor, and turn five 401s into one refresh.',
      'icon': Icons.key,
      'color': Colors.indigo,
      'screen': const Day38LessonView(),
    },
    {
      'day': 'Day 39',
      'title': 'Performance & DevTools',
      'description':
          'See rebuilds, lazy lists, work in build(), isolates and repaints — then measure it properly in DevTools.',
      'icon': Icons.speed,
      'color': Colors.lightGreen,
      'screen': const Day39LessonView(),
    },
    {
      'day': 'Day 40',
      'title': 'Release Builds & Environments',
      'description':
          'Build modes, dev/prod config with --dart-define, Play Store signing, versioning and obfuscation.',
      'icon': Icons.rocket_launch_outlined,
      'color': Colors.deepPurple,
      'screen': const Day40LessonView(),
    },
    {
      'day': 'Day 41',
      'title': 'Localization (English & አማርኛ)',
      'description':
          'ARB files, generated AppLocalizations, plurals, select, and locale-aware dates and currency.',
      'icon': Icons.translate,
      'color': Colors.teal,
      'screen': const Day41LessonView(),
    },
    {
      'day': 'Day 42',
      'title': 'Isolates & Background Concurrency',
      'description': 'Running heavy CPU work off the main UI thread with compute() and Isolates.',
      'icon': Icons.memory,
      'color': const Color(0xFF00B4D8),
      'screen': const Day42LessonView(),
    },
    {
      'day': 'Day 43',
      'title': 'Offline-First & Background Sync',
      'description': 'Optimistic UI updates, local mutation outbox and automatic background sync.',
      'icon': Icons.cloud_off,
      'color': const Color(0xFF2EC4B6),
      'screen': const Day43LessonView(),
    },
    {
      'day': 'Day 44',
      'title': 'Biometrics & App Lifecycle Privacy',
      'description': 'PIN keypad, biometric challenge simulation and app switcher content obscuring.',
      'icon': Icons.security,
      'color': const Color(0xFFE63946),
      'screen': const Day44LessonView(),
    },
    {
      'day': 'Day 45',
      'title': 'CI/CD Pipelines & Crash Reporting',
      'description': 'Automated GitHub Actions workflow, error boundaries and Crashlytics breadcrumbs.',
      'icon': Icons.build_circle,
      'color': const Color(0xFF6C5CE7),
      'screen': const Day45LessonView(),
    },
    {
      'day': 'Day 46',
      'title': 'Design Systems & Atomic Tokens',
      'description': 'ThemeExtensions, spacing/radius tokens and multi-variant atomic components.',
      'icon': Icons.palette_outlined,
      'color': const Color(0xFF6366F1),
      'screen': const Day46LessonView(),
    },
    {
      'day': 'Day 47',
      'title': 'Accessibility & Semantics Tree',
      'description': 'Screen readers, VoiceOver/TalkBack testing, Semantics & MergeSemantics.',
      'icon': Icons.accessibility_new,
      'color': const Color(0xFF00B894),
      'screen': const Day47LessonView(),
    },
    {
      'day': 'Day 48',
      'title': 'CustomPainter & 2D Canvas',
      'description': 'Direct Impeller/Skia canvas drawing, paths, cubic bezier curves and dials.',
      'icon': Icons.brush,
      'color': const Color(0xFFFF7675),
      'screen': const Day48LessonView(),
    },
    {
      'day': 'Day 49',
      'title': 'Deep Linking & URL Routing',
      'description': 'Universal Links, URL schemes, query parameters and routing fallbacks.',
      'icon': Icons.link,
      'color': const Color(0xFF0984E3),
      'screen': const Day49LessonView(),
    },
    {
      'day': 'Day 50',
      'title': 'Memory Profiling & Leak Prevention',
      'description': 'DevTools memory analysis, subscription disposal and OOM leak prevention.',
      'icon': Icons.memory_outlined,
      'color': const Color(0xFF10AC84),
      'screen': const Day50LessonView(),
    },
    {
      'day': 'Day 51',
      'title': 'GraphQL & WebSocket Subscriptions',
      'description': 'GraphQL queries, avoiding over-fetching and live WebSocket subscription streams.',
      'icon': Icons.hub_outlined,
      'color': const Color(0xFFE535AB),
      'screen': const Day51LessonView(),
    },
    {
      'day': 'Day 52',
      'title': 'Platform Channels & Native Interop',
      'description': 'MethodChannel, native Kotlin/Swift calls, battery level and platform exceptions.',
      'icon': Icons.phone_android_outlined,
      'color': const Color(0xFF00CEC9),
      'screen': const Day52LessonView(),
    },
    {
      'day': 'Day 53',
      'title': 'Secure Token Storage & Encryption',
      'description': 'Hardware Keychain & Keystore, memory scrubbing and biometric-bound encryption.',
      'icon': Icons.vpn_key_outlined,
      'color': const Color(0xFFFFA801),
      'screen': const Day53LessonView(),
    },
    {
      'day': 'Day 54',
      'title': 'Skeletons & Micro-Interactions',
      'description': 'Shimmer placeholders, perceived speed optimization and spring physics bursts.',
      'icon': Icons.auto_awesome,
      'color': const Color(0xFF00D2D3),
      'screen': const Day54LessonView(),
    },
    {
      'day': 'Day 55',
      'title': 'Bluetooth LE & GATT Architecture',
      'description': 'GAP advertising, GATT profiles, MTU negotiation and real-time hardware sensor streams.',
      'icon': Icons.bluetooth_searching,
      'color': const Color(0xFF0984E3),
      'screen': const Day55LessonView(),
    },
    {
      'day': 'Day 56',
      'title': 'Deferred Components & Dynamic Modules',
      'description': 'AOT code splitting, loadLibrary(), Play Feature Delivery and bundle size optimization.',
      'icon': Icons.dashboard_customize,
      'color': const Color(0xFF2C3E50),
      'screen': const Day56LessonView(),
    },
    {
      'day': 'Day 57',
      'title': 'WorkManager & Background Sync',
      'description': 'Headless isolates, WorkManager job constraints, Doze mode and periodic background sync.',
      'icon': Icons.schedule,
      'color': const Color(0xFF1B1464),
      'screen': const Day57LessonView(),
    },
    {
      'day': 'Day 58',
      'title': 'Push Notifications & FCM Architecture',
      'description': 'APNs/FCM tokens, 3 app lifecycle states, silent data pushes and deep link intent routing.',
      'icon': Icons.notifications_active,
      'color': const Color(0xFFE65100),
      'screen': const Day58LessonView(),
    },
    {
      'day': 'Day 59',
      'title': 'Multi-Flavor & Environments',
      'description': 'Android productFlavors, iOS schemes, compile-time configs and environment isolation.',
      'icon': Icons.layers,
      'color': const Color(0xFF10AC84),
      'screen': const Day59LessonView(),
    },
    {
      'day': 'Day 60',
      'title': 'Performance, Frame Budget & Hardening',
      'description': 'UI/Raster thread budgets, 16.6ms jank detection, Impeller and production obfuscation.',
      'icon': Icons.speed,
      'color': const Color(0xFF6C5CE7),
      'screen': const Day60LessonView(),
    },
    {
      'day': 'Day 61',
      'title': 'CI/CD Pipelines & Quality Gates',
      'description': 'GitHub Actions, automated test matrices, coverage gates and store artifact distribution.',
      'icon': Icons.integration_instructions,
      'color': const Color(0xFF24292E),
      'screen': const Day61LessonView(),
    },
    {
      'day': 'Day 62',
      'title': 'Fastlane & Store Automation',
      'description': 'iOS match code signing, Google Play supply, TestFlight and staged phased rollouts.',
      'icon': Icons.rocket_launch,
      'color': const Color(0xFF006266),
      'screen': const Day62LessonView(),
    },
    {
      'day': 'Day 63',
      'title': 'GitHub Portfolio & Architecture Showcase',
      'description': 'Architecture diagrams, ADRs, trade-off matrices, and recruiter-ready repository polish.',
      'icon': Icons.auto_awesome_motion,
      'color': const Color(0xFF6C5CE7),
      'screen': const Day63LessonView(),
    },
    {
      'day': 'Day 64',
      'title': 'System Design & Interview Mastery',
      'description': '3-tree reconciliation, microtask event loops, offline outbox engines and system design.',
      'icon': Icons.psychology,
      'color': const Color(0xFF2C3E50),
      'screen': const Day64LessonView(),
    },
    {
      'day': 'Day 65',
      'title': 'Live Coding Challenges',
      'description': 'Timed coding challenges, LRU caches, tree traversals and interview strategy patterns.',
      'icon': Icons.terminal,
      'color': const Color(0xFFE17055),
      'screen': const Day65LessonView(),
    },
    {
      'day': 'Day 66',
      'title': 'Package Publishing & OSS',
      'description': 'Publish packages to pub.dev, pub points scoring, and open source contribution workflow.',
      'icon': Icons.inventory_2,
      'color': const Color(0xFF00B894),
      'screen': const Day66LessonView(),
    },
    {
      'day': 'Day 67',
      'title': 'Engineering Leadership & Reviews',
      'description': 'Constructive PR reviews, conventional comments, RFC checklists and tech debt triage.',
      'icon': Icons.groups,
      'color': const Color(0xFF0984E3),
      'screen': const Day67LessonView(),
    },
    {
      'day': 'Day 68',
      'title': 'Observability & Feature Flags',
      'description': 'Global error boundaries, breadcrumb telemetry, gradual rollouts & kill switches.',
      'icon': Icons.monitor_heart,
      'color': const Color(0xFFD63031),
      'screen': const Day68LessonView(),
    },
    {
      'day': 'Day 69',
      'title': 'Security Hardening & Pinning',
      'description': 'TLS SPKI certificate pinning, Dart obfuscation, secure storage & release security audits.',
      'icon': Icons.security,
      'color': const Color(0xFF2D3436),
      'screen': const Day69LessonView(),
    },
    {
      'day': 'Day 70',
      'title': 'Capstone & Career Launchpad',
      'description': 'XYZ resume bullet transformer, 70-day mastery summary & career launch checklist.',
      'icon': Icons.workspace_premium,
      'color': const Color(0xFFFDCB6E),
      'screen': const Day70LessonView(),
    },
    {
      'day': 'Day 71',
      'title': 'Accessibility & Inclusive Design',
      'description': 'Semantics tree auditing, WCAG contrast checking, screen reader testing & a11y checklists.',
      'icon': Icons.accessibility_new,
      'color': const Color(0xFF6C5CE7),
      'screen': const Day71LessonView(),
    },
    {
      'day': 'Day 72',
      'title': 'i18n & l10n',
      'description': 'ARB localization, ICU pluralization, locale switching & RTL layout support.',
      'icon': Icons.translate,
      'color': const Color(0xFF00CEC9),
      'screen': const Day72LessonView(),
    },
    {
      'day': 'Day 73',
      'title': 'Advanced Animations',
      'description': 'Curve visualizers, explicit controllers, staggered intervals & Hero transitions.',
      'icon': Icons.animation,
      'color': const Color(0xFFE84393),
      'screen': const Day73LessonView(),
    },
    {
      'day': 'Day 74',
      'title': 'Design Patterns',
      'description': 'Repository, Observer, Strategy, Factory patterns & avoiding God Widget anti-patterns.',
      'icon': Icons.architecture,
      'color': const Color(0xFF636E72),
      'screen': const Day74LessonView(),
    },
    {
      'day': 'Day 75',
      'title': 'Modular Architecture',
      'description': 'Melos mono-repos, feature package boundaries & dependency inversion.',
      'icon': Icons.view_module,
      'color': const Color(0xFF0984E3),
      'screen': const Day75LessonView(),
    },
    {
      'day': 'Day 76',
      'title': 'GraphQL & Subscriptions',
      'description': 'Queries, mutations, normalized caching & WebSocket real-time subscriptions.',
      'icon': Icons.hub,
      'color': const Color(0xFFE17055),
      'screen': const Day76LessonView(),
    },
    {
      'day': 'Day 77',
      'title': 'AI/ML in Flutter',
      'description': 'On-device TFLite inference, ML Kit & cloud Gemini API hybrid architectures.',
      'icon': Icons.smart_toy,
      'color': const Color(0xFF6C5CE7),
      'screen': const Day77LessonView(),
    },
    {
      'day': 'Day 78',
      'title': 'Web & Desktop',
      'description': 'Responsive breakpoints, adaptive scaffolds & multi-platform distribution.',
      'icon': Icons.devices,
      'color': const Color(0xFF00B894),
      'screen': const Day78LessonView(),
    },
    {
      'day': 'Day 79',
      'title': 'Analytics & A/B Testing',
      'description': 'Conversion funnels, Firebase Analytics event taxonomy & Remote Config experiments.',
      'icon': Icons.insights,
      'color': const Color(0xFFFDCB6E),
      'screen': const Day79LessonView(),
    },
    {
      'day': 'Day 80',
      'title': 'Custom RenderObjects',
      'description': 'BoxConstraints layout protocol, RenderBox performLayout, paint & lifecycle.',
      'icon': Icons.layers,
      'color': const Color(0xFF00CEC9),
      'screen': const Day80LessonView(),
    },
    {
      'day': 'Day 81',
      'title': 'Dart FFI & Native Interop',
      'description': 'Direct C/Rust bindings with dart:ffi, ffigen, Arena memory safety & Pigeon.',
      'icon': Icons.memory,
      'color': const Color(0xFFE17055),
      'screen': const Day81LessonView(),
    },
    {
      'day': 'Day 82',
      'title': 'Store Release & Fastlane',
      'description': 'Play Store & App Store pipelines, code signing, Fastlane match & staged rollouts.',
      'icon': Icons.rocket_launch,
      'color': const Color(0xFF0984E3),
      'screen': const Day82LessonView(),
    },
    {
      'day': 'Day 83',
      'title': 'Golden Testing & Visual QA',
      'description': 'Pixel regression tests with matchesGoldenFile, font loading & CI-safe matrices.',
      'icon': Icons.compare,
      'color': const Color(0xFF6C5CE7),
      'screen': const Day83LessonView(),
    },
    {
      'day': 'Day 84',
      'title': 'Integration & Patrol E2E',
      'description': 'End-to-end device flows, Patrol native permission dialogs & CI device farms.',
      'icon': Icons.verified_user,
      'color': const Color(0xFF00B894),
      'screen': const Day84LessonView(),
    },
    {
      'day': 'Day 85',
      'title': 'App Startup & Bundle Size',
      'description': 'Cold-start TTID optimization, --analyze-size, WebP/SVG assets & split APKs.',
      'icon': Icons.speed,
      'color': const Color(0xFFE84393),
      'screen': const Day85LessonView(),
    },
    {
      'day': 'Day 86',
      'title': 'In-App Purchases',
      'description': 'Subscriptions, entitlements, server-side receipt verification & store compliance.',
      'icon': Icons.credit_card,
      'color': const Color(0xFF00CEC9),
      'screen': const Day86LessonView(),
    },
    {
      'day': 'Day 87',
      'title': 'Impeller & Shaders',
      'description': 'Custom GLSL fragment shaders, uniforms, AnimatedSampler & Impeller GPU pipelines.',
      'icon': Icons.auto_awesome,
      'color': const Color(0xFF6C5CE7),
      'screen': const Day87LessonView(),
    },
    {
      'day': 'Day 88',
      'title': 'Drift SQL & Migrations',
      'description': 'Type-safe SQLite, schemaVersion upgrades, indexing & batch transaction tuning.',
      'icon': Icons.storage,
      'color': const Color(0xFF00B894),
      'screen': const Day88LessonView(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.flutter_dash, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Lessons Dashboard'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF02569B), Color(0xFF0175C2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  '📚 Interactive Curriculum',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'From Zero to Employed',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Tap any card below to launch the live interactive playground for that day\'s lesson!',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Lesson List
          ...lessons.map((lesson) {
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor: (lesson['color'] as Color).withAlpha(40),
                  child: Icon(
                    lesson['icon'] as IconData,
                    color: lesson['color'] as Color,
                  ),
                ),
                title: Row(
                  children: [
                    Text(
                      lesson['day'] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: lesson['color'] as Color,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        lesson['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    lesson['description'] as String,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => lesson['screen'] as Widget,
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
