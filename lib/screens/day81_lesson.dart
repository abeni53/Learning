import 'package:flutter/material.dart';

class Day81LessonView extends StatefulWidget {
  const Day81LessonView({super.key});
  @override
  State<Day81LessonView> createState() => _Day81LessonViewState();
}

class _Day81LessonViewState extends State<Day81LessonView> {
  int _selectedType = 0;
  int _selectedUseCase = 0;

  static const _ffiTypes = [
    'Primitives',
    'Strings (Utf8)',
    'Structs',
    'Callbacks',
  ];
  static const _ffiTypeDescs = [
    'C: int32_t add(int32_t a, int32_t b)\nDart FFI: Int32 Function(Int32, Int32) → int Function(int, int)\nZero-copy, zero allocation — fastest possible call.',
    'C: const char* greet(const char* name)\nDart FFI: Pointer<Utf8> via package:ffi\nAlways free allocated C strings with malloc.free() or Arena!',
    'C: typedef struct { double x; double y; } Point;\nDart FFI: final class Point extends Struct { @Double() external double x; }\nMatches C memory layout directly.',
    'C: void on_progress(void (*cb)(int32_t))\nDart FFI: NativeCallable<Void Function(Int32)>.listener(cb)\nSafe to invoke from background native threads!',
  ];

  static const _useCases = [
    'CPU / Crypto / Rust',
    'OS Sensors / Camera',
    'Type-Safe Plugin API',
  ];
  static const _useCaseDescs = [
    'Use dart:ffi + Isolate.run()\nDirect C-ABI calls with zero serialization overhead. Ideal for SQLite, image processing, audio DSP, or Rust crates.',
    'Use MethodChannel / EventChannel\nBest when you need Android/iOS platform SDKs (Biometrics, Bluetooth, Camera) where UI/OS permissions live.',
    'Use Pigeon\nGenerates type-safe Dart, Kotlin, and Swift channel boilerplate from a single schema file — eliminates manual codec bugs.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 81 · Dart FFI & Native Interop')),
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
                    '⚡ Dart FFI & C/Rust Interop',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• dart:ffi calls C/C++/Rust libraries directly without JSON/codec overhead\n'
                    '• DynamicLibrary.open() loads .so (Android), .dylib (macOS), .dll (Windows)\n'
                    '• package:ffigen auto-generates Dart bindings from C .h headers\n'
                    '• Memory safety: wrap allocations in using((Arena arena) { ... })\n'
                    '• Run heavy native calls inside Isolate.run() to prevent UI jank',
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
                    '🧬 FFI Type & Memory Mapper',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_ffiTypes.length, (i) {
                      final selected = i == _selectedType;
                      return ChoiceChip(
                        label: Text(_ffiTypes[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedType = i),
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
                      _ffiTypeDescs[_selectedType],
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
                    '🧭 Interop Architecture Advisor',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_useCases.length, (i) {
                      final selected = i == _selectedUseCase;
                      return ChoiceChip(
                        label: Text(_useCases[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF00B894),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedUseCase = i),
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
                      _useCaseDescs[_selectedUseCase],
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
                    '📋 Safe FFI Call with Arena',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'typedef HashNative = Int32 Function(Pointer<Utf8>);\n'
                    'typedef HashDart = int Function(Pointer<Utf8>);\n\n'
                    'final lib = DynamicLibrary.open(\'libcrypto_core.so\');\n'
                    'final hashFn = lib.lookupFunction<HashNative, HashDart>(\'fast_hash\');\n\n'
                    'int computeHash(String input) => using((Arena arena) {\n'
                    '  final ptr = input.toNativeUtf8(allocator: arena);\n'
                    '  return hashFn(ptr); // Arena frees ptr automatically\n'
                    '});',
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
