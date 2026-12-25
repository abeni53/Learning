/// The single source of truth for the curriculum. Both the Skill Tracker and
/// the Roadmap are derived from this list, so they can no longer disagree.
enum RoadmapPhase {
  dart('Dart Foundations'),
  ui('Flutter UI & Interaction'),
  stateAndNetworking('State Management & Networking'),
  backendAndStorage('Firebase & Local Storage'),
  architecture('Architecture & Code Quality'),
  portfolio('Portfolio & Career');

  const RoadmapPhase(this.title);

  final String title;
}

class Skill {
  const Skill(this.id, this.title, this.phase, {this.day});

  /// Persisted as the storage key. Renaming an id silently drops the user's
  /// saved progress for it, so treat ids as permanent.
  final String id;
  final String title;
  final RoadmapPhase phase;

  /// The lesson that teaches this skill; null for portfolio milestones.
  final int? day;
}

/// The most recent lesson in the dashboard. A test asserts every day up to
/// this one has at least one tracked skill.
const latestLessonDay = 88;

const skillCatalog = <Skill>[
  // Dart Foundations
  Skill(
    'dart_basics',
    'Variables, types & null safety',
    RoadmapPhase.dart,
    day: 1,
  ),
  Skill('dart_oop', 'Classes, interfaces & mixins', RoadmapPhase.dart, day: 2),
  Skill(
    'dart_async',
    'Futures, async/await & Streams',
    RoadmapPhase.dart,
    day: 2,
  ),

  // Flutter UI & Interaction
  Skill(
    'ui_layouts',
    'Column, Row, Stack & Container',
    RoadmapPhase.ui,
    day: 3,
  ),
  Skill(
    'ui_lists',
    'ListView.builder, GridView & Dismissible',
    RoadmapPhase.ui,
    day: 4,
  ),
  Skill('ui_forms', 'Forms, controllers & validation', RoadmapPhase.ui, day: 5),
  Skill('ui_navigation', 'Navigator push & pop', RoadmapPhase.ui, day: 6),
  Skill(
    'ui_implicit_animations',
    'Implicit animations',
    RoadmapPhase.ui,
    day: 7,
  ),
  Skill(
    'ui_value_notifier',
    'ValueNotifier & targeted rebuilds',
    RoadmapPhase.ui,
    day: 8,
  ),
  Skill('ui_slivers', 'Slivers & CustomScrollView', RoadmapPhase.ui, day: 26),
  Skill(
    'ui_responsive',
    'Responsive & adaptive layouts',
    RoadmapPhase.ui,
    day: 29,
  ),
  Skill(
    'ui_explicit_animations',
    'Explicit animations & Hero',
    RoadmapPhase.ui,
    day: 30,
  ),
  Skill(
    'ui_keys_trees',
    'Keys, BuildContext & the three trees',
    RoadmapPhase.ui,
    day: 36,
  ),
  Skill('ui_performance', 'Performance & DevTools', RoadmapPhase.ui, day: 39),
  Skill(
    'ui_localization',
    'Localization: ARB files, plurals & formats',
    RoadmapPhase.ui,
    day: 41,
  ),
  Skill(
    'dart_isolates',
    'Isolates, compute() & background concurrency',
    RoadmapPhase.architecture,
    day: 42,
  ),
  Skill(
    'offline_first_sync',
    'Offline-first architecture & sync queues',
    RoadmapPhase.backendAndStorage,
    day: 43,
  ),
  Skill(
    'security_biometrics',
    'Biometric auth, lifecycle privacy & PIN locks',
    RoadmapPhase.architecture,
    day: 44,
  ),
  Skill(
    'cicd_crash_reporting',
    'CI/CD GitHub Actions & Crashlytics breadcrumbs',
    RoadmapPhase.architecture,
    day: 45,
  ),
  Skill(
    'design_system_tokens',
    'Design systems, ThemeExtensions & atomic tokens',
    RoadmapPhase.ui,
    day: 46,
  ),
  Skill(
    'a11y_semantics',
    'Accessibility, Semantics tree & screen readers',
    RoadmapPhase.ui,
    day: 47,
  ),
  Skill(
    'custom_painter_graphics',
    'CustomPainter, Canvas 2D graphics & Impeller rendering',
    RoadmapPhase.ui,
    day: 48,
  ),
  Skill(
    'deep_linking_routing',
    'Deep linking, App Links & query parameter routing',
    RoadmapPhase.stateAndNetworking,
    day: 49,
  ),
  Skill(
    'memory_profiling_leaks',
    'Memory profiling, leak detection & disposal lifecycles',
    RoadmapPhase.architecture,
    day: 50,
  ),
  Skill(
    'graphql_subscriptions',
    'GraphQL queries, mutations & real-time subscriptions',
    RoadmapPhase.stateAndNetworking,
    day: 51,
  ),
  Skill(
    'platform_channels_native',
    'Platform Channels, MethodChannel & native Android/iOS interop',
    RoadmapPhase.architecture,
    day: 52,
  ),
  Skill(
    'secure_storage_encryption',
    'Keychain, Keystore & hardware-backed token encryption',
    RoadmapPhase.backendAndStorage,
    day: 53,
  ),
  Skill(
    'skeletons_micro_interactions',
    'Shimmer skeleton loaders & physics micro-interactions',
    RoadmapPhase.ui,
    day: 54,
  ),
  Skill(
    'ble_gatt_architecture',
    'Bluetooth LE, GATT profiles & real-time sensor streams',
    RoadmapPhase.architecture,
    day: 55,
  ),
  Skill(
    'deferred_components_aot',
    'AOT code splitting, loadLibrary() & deferred components',
    RoadmapPhase.architecture,
    day: 56,
  ),
  Skill(
    'workmanager_background_sync',
    'Headless background processing, WorkManager & periodic sync',
    RoadmapPhase.architecture,
    day: 57,
  ),
  Skill(
    'push_notifications_fcm',
    'FCM & APNs push notifications, payload contracts & deep linking',
    RoadmapPhase.backendAndStorage,
    day: 58,
  ),
  Skill(
    'flavors_build_variants',
    'Multi-flavor architecture, productFlavors & environment configs',
    RoadmapPhase.architecture,
    day: 59,
  ),
  Skill(
    'performance_profiling_hardening',
    'Frame budget profiling, jank telemetry & release obfuscation',
    RoadmapPhase.architecture,
    day: 60,
  ),

  // State Management & Networking
  Skill(
    'net_rest',
    'REST APIs, JSON & FutureBuilder',
    RoadmapPhase.stateAndNetworking,
    day: 9,
  ),
  Skill(
    'state_riverpod',
    'Riverpod basics',
    RoadmapPhase.stateAndNetworking,
    day: 10,
  ),
  Skill(
    'state_riverpod_async',
    'FutureProvider & async state',
    RoadmapPhase.stateAndNetworking,
    day: 11,
  ),
  Skill(
    'net_lists',
    'Rendering API data in lists',
    RoadmapPhase.stateAndNetworking,
    day: 12,
  ),
  Skill(
    'net_models',
    'Type-safe models with fromJson',
    RoadmapPhase.stateAndNetworking,
    day: 13,
  ),
  Skill('net_post', 'POST requests', RoadmapPhase.stateAndNetworking, day: 14),
  Skill(
    'net_dio',
    'Dio client setup',
    RoadmapPhase.stateAndNetworking,
    day: 15,
  ),
  Skill(
    'net_interceptors',
    'Dio interceptors',
    RoadmapPhase.stateAndNetworking,
    day: 22,
  ),
  Skill(
    'net_token_refresh',
    'Secure token storage & automatic refresh',
    RoadmapPhase.stateAndNetworking,
    day: 38,
  ),
  Skill(
    'net_freezed',
    'Freezed & code generation',
    RoadmapPhase.stateAndNetworking,
    day: 23,
  ),
  Skill('state_bloc', 'BLoC & Cubit', RoadmapPhase.stateAndNetworking, day: 24),
  Skill(
    'nav_go_router',
    'GoRouter & deep linking',
    RoadmapPhase.stateAndNetworking,
    day: 25,
  ),
  Skill(
    'net_websockets',
    'WebSockets & real-time data',
    RoadmapPhase.stateAndNetworking,
    day: 28,
  ),
  Skill(
    'state_notifier',
    'Notifier & AsyncNotifier',
    RoadmapPhase.stateAndNetworking,
    day: 31,
  ),
  Skill(
    'net_pagination',
    'Pagination & infinite scroll',
    RoadmapPhase.stateAndNetworking,
    day: 37,
  ),

  // Firebase & Local Storage
  Skill(
    'fb_auth',
    'Firebase Authentication',
    RoadmapPhase.backendAndStorage,
    day: 16,
  ),
  Skill(
    'store_prefs',
    'SharedPreferences',
    RoadmapPhase.backendAndStorage,
    day: 17,
  ),
  Skill(
    'fb_firestore',
    'Cloud Firestore',
    RoadmapPhase.backendAndStorage,
    day: 18,
  ),
  Skill(
    'store_hive',
    'Hive local database',
    RoadmapPhase.backendAndStorage,
    day: 27,
  ),
  Skill(
    'store_persisted_state',
    'Persisting app state with Hive + Riverpod',
    RoadmapPhase.backendAndStorage,
    day: 35,
  ),

  // Architecture & Code Quality
  Skill(
    'arch_clean',
    'Clean Architecture layers',
    RoadmapPhase.architecture,
    day: 19,
  ),
  Skill(
    'arch_di',
    'Dependency injection with get_it',
    RoadmapPhase.architecture,
    day: 20,
  ),
  Skill(
    'test_basics',
    'Unit & widget testing',
    RoadmapPhase.architecture,
    day: 21,
  ),
  Skill(
    'arch_errors',
    'Typed failures & error architecture',
    RoadmapPhase.architecture,
    day: 32,
  ),
  Skill(
    'test_mocks',
    'Mocking with mocktail',
    RoadmapPhase.architecture,
    day: 33,
  ),
  Skill(
    'test_bloc_golden',
    'bloc_test & golden tests',
    RoadmapPhase.architecture,
    day: 34,
  ),
  Skill(
    'ship_release_builds',
    'Release builds, environments & signing',
    RoadmapPhase.architecture,
    day: 40,
  ),

  // Portfolio & Career
  Skill('proj_ecommerce', 'Build an e-commerce app', RoadmapPhase.portfolio),
  Skill('proj_chat', 'Build a real-time chat app', RoadmapPhase.portfolio),
  Skill(
    'proj_hardening',
    'Add error handling & tests to your projects',
    RoadmapPhase.portfolio,
  ),
  Skill(
    'proj_github',
    'Publish projects with READMEs & screenshots',
    RoadmapPhase.portfolio,
  ),
  Skill('proj_ci', 'Run tests automatically in CI', RoadmapPhase.portfolio),
  Skill(
    'cicd_pipeline_quality_gates',
    'GitHub Actions CI/CD, quality gates & test matrix automation',
    RoadmapPhase.portfolio,
    day: 61,
  ),
  Skill(
    'fastlane_publishing_automation',
    'Fastlane match code signing, supply Play Store & TestFlight delivery',
    RoadmapPhase.portfolio,
    day: 62,
  ),
  Skill(
    'portfolio_architecture_showcase',
    'Architecture documentation, ADRs & GitHub portfolio polish',
    RoadmapPhase.portfolio,
    day: 63,
  ),
  Skill(
    'system_design_interviews',
    'Flutter engine internals, 3-tree reconciliation & system design',
    RoadmapPhase.portfolio,
    day: 64,
  ),
  Skill(
    'live_coding_challenges',
    'Timed live-coding challenges, LRU caches & tree traversals',
    RoadmapPhase.portfolio,
    day: 65,
  ),
  Skill(
    'package_publishing_oss',
    'Pub.dev publishing pipeline, pub points & open source contributions',
    RoadmapPhase.portfolio,
    day: 66,
  ),
  Skill(
    'engineering_leadership_reviews',
    'Constructive code reviews, RFCs & tech debt triage',
    RoadmapPhase.portfolio,
    day: 67,
  ),
  Skill(
    'production_observability_flags',
    'Error boundaries, Crashlytics breadcrumbs, gradual rollouts & kill switches',
    RoadmapPhase.portfolio,
    day: 68,
  ),
  Skill(
    'security_hardening_pinning',
    'TLS SPKI certificate pinning, Dart obfuscation & secure token storage',
    RoadmapPhase.portfolio,
    day: 69,
  ),
  Skill(
    'capstone_career_launchpad',
    'XYZ impact resume bullets, capstone showcase & career launch readiness',
    RoadmapPhase.portfolio,
    day: 70,
  ),
  Skill(
    'accessibility_inclusive_design',
    'Semantics tree auditing, WCAG contrast & screen reader testing',
    RoadmapPhase.portfolio,
    day: 71,
  ),
  Skill(
    'i18n_localization',
    'ARB localization, ICU pluralization & RTL layout support',
    RoadmapPhase.portfolio,
    day: 72,
  ),
  Skill(
    'advanced_animations_motion',
    'Staggered animations, curves & Hero transitions',
    RoadmapPhase.portfolio,
    day: 73,
  ),
  Skill(
    'design_patterns_antipatterns',
    'Repository, Observer, Strategy patterns & avoiding anti-patterns',
    RoadmapPhase.portfolio,
    day: 74,
  ),
  Skill(
    'modular_architecture_monorepo',
    'Melos mono-repos, feature modules & dependency inversion',
    RoadmapPhase.portfolio,
    day: 75,
  ),
  Skill(
    'graphql_realtime_subscriptions',
    'GraphQL queries, mutations & WebSocket subscriptions',
    RoadmapPhase.portfolio,
    day: 76,
  ),
  Skill(
    'ai_ml_flutter_integration',
    'On-device TFLite inference & cloud Gemini API integration',
    RoadmapPhase.portfolio,
    day: 77,
  ),
  Skill(
    'web_desktop_adaptation',
    'Responsive breakpoints & adaptive Web/Desktop scaffolds',
    RoadmapPhase.portfolio,
    day: 78,
  ),
  Skill(
    'monitoring_analytics_ab_testing',
    'Conversion funnels, Firebase Analytics & A/B testing',
    RoadmapPhase.portfolio,
    day: 79,
  ),
  Skill(
    'custom_render_objects',
    'BoxConstraints layout protocol, RenderBox performLayout & custom paint',
    RoadmapPhase.portfolio,
    day: 80,
  ),
  Skill(
    'dart_ffi_native_interop',
    'Direct C/Rust bindings with dart:ffi, Arena memory safety & Pigeon',
    RoadmapPhase.portfolio,
    day: 81,
  ),
  Skill(
    'store_release_fastlane',
    'Play Store & App Store deployment, code signing, Fastlane & staged rollouts',
    RoadmapPhase.portfolio,
    day: 82,
  ),
  Skill(
    'golden_testing_visual_qa',
    'Golden pixel regression tests, font determinism & theme/size matrices',
    RoadmapPhase.portfolio,
    day: 83,
  ),
  Skill(
    'integration_patrol_e2e',
    'End-to-end integration tests, Patrol native dialogs & flakiness elimination',
    RoadmapPhase.portfolio,
    day: 84,
  ),
  Skill(
    'startup_bundle_optimization',
    'Cold-start TTID optimization, --analyze-size & asset/ABI shrinking',
    RoadmapPhase.portfolio,
    day: 85,
  ),
  Skill(
    'in_app_purchases_subscriptions',
    'In-app purchases, subscriptions, receipt verification & store compliance',
    RoadmapPhase.portfolio,
    day: 86,
  ),
  Skill(
    'impeller_fragment_shaders',
    'Custom GLSL fragment shaders, uniforms, AnimatedSampler & Impeller',
    RoadmapPhase.portfolio,
    day: 87,
  ),
  Skill(
    'drift_sql_migrations',
    'Type-safe SQLite with Drift, schema migrations, indexing & batching',
    RoadmapPhase.portfolio,
    day: 88,
  ),
  Skill('proj_interviews', 'Practise mock interviews', RoadmapPhase.portfolio),
];

List<Skill> skillsIn(RoadmapPhase phase) =>
    skillCatalog.where((s) => s.phase == phase).toList(growable: false);

/// Written only when the progress box is created for the first time: the
/// lessons you built yourself (days 1–28) and the projects already done.
final Set<String> initialCompletedSkillIds = {
  for (final skill in skillCatalog)
    if (skill.day != null && skill.day! <= 28) skill.id,
  'proj_ecommerce',
  'proj_chat',
  'proj_hardening',
};

/// Collapses lesson days into a readable range, e.g. `Days 3–8, 26, 29–30`.
String describeDays(Iterable<int> days) {
  final sorted = days.toSet().toList()..sort();
  if (sorted.isEmpty) return '';

  final parts = <String>[];
  var start = sorted.first;
  var previous = start;

  void closeRange() =>
      parts.add(start == previous ? '$start' : '$start–$previous');

  for (final day in sorted.skip(1)) {
    if (day == previous + 1) {
      previous = day;
      continue;
    }
    closeRange();
    start = previous = day;
  }
  closeRange();

  return '${sorted.length == 1 ? 'Day' : 'Days'} ${parts.join(', ')}';
}
