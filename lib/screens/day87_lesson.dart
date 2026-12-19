import 'package:flutter/material.dart';

class Day87LessonView extends StatefulWidget {
  const Day87LessonView({super.key});
  @override
  State<Day87LessonView> createState() => _Day87LessonViewState();
}

class _Day87LessonViewState extends State<Day87LessonView> {
  int _selectedStage = 0;
  int _selectedEffect = 0;

  static const _stages = [
    'Uniforms (setFloat)',
    'Sampler2D (Child UI)',
    'Impeller vs Skia',
    'pubspec.yaml',
  ];
  static const _stageDescs = [
    'Dart passes numbers into GLSL via `shader.setFloat(idx, val)`.\nOrder MUST match GLSL `uniform` declarations (e.g., uTime = 0, uSize = 1,2).',
    'Wrap any Flutter widget in `AnimatedSampler` (from `flutter_shaders`) to capture its rendered pixels as a `sampler2D uTexture` inside your `.frag` file.',
    'Skia compiled SkSL shaders lazily on first frame (causing stutter).\nImpeller precompiles all shaders at build time into Metal/Vulkan pipelines — 0 jank!',
    'Register every `.frag` file under `flutter: shaders:` so Flutter compiles it into SPIR-V / Metal during `flutter build`.',
  ];

  static const _effects = [
    'Animated Mesh Gradient',
    'Water Ripple',
    'Frosted Glass',
    'CRT / Glitch',
  ];
  static const _effectDescs = [
    'Math: Combine `sin(uv.x * 3.0 + uTime)` and `mix()` between 3 brand colors.\nGPU Cost: Very low — pure ALU math with zero texture reads.',
    'Math: Offset `uv` radially from touch point using `sin(dist * 20.0 - uTime * 6.0)`.\nGPU Cost: Low — 1 texture sample per pixel.',
    'Math: 2-pass separable Gaussian blur or `ImageFilter.blur` + noise grain.\nGPU Cost: Medium — keep blur radius bounded and wrap in `RepaintBoundary`.',
    'Math: Shift R/G/B channels by small horizontal `uv.x` offsets + scanline `sin(uv.y * 800.0)`.\nGPU Cost: Low — 3 texture samples per pixel.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 87 · Impeller & Shaders')),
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
                    '✨ Impeller & GPU Fragment Shaders',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Impeller precompiles shaders at build time — zero runtime shader jank\n'
                    '• Author GLSL `.frag` programs and list them under `flutter: shaders:`\n'
                    '• Cache `FragmentProgram.fromAsset()` once; reuse `FragmentShader`\n'
                    '• Pass time, resolution & touch coords with `shader.setFloat(i, v)`\n'
                    '• Use `AnimatedSampler` to apply GPU effects to any live widget subtree',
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
                    '⚙️ Shader Pipeline Inspector',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_stages.length, (i) {
                      final selected = i == _selectedStage;
                      return ChoiceChip(
                        label: Text(_stages[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedStage = i),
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
                      _stageDescs[_selectedStage],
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
                    '🎨 GPU Effect Recipe Picker',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_effects.length, (i) {
                      final selected = i == _selectedEffect;
                      return ChoiceChip(
                        label: Text(_effects[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF6C5CE7),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedEffect = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _effectDescs[_selectedEffect],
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
                    '📋 FragmentShader Painter Pattern',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'final program = await FragmentProgram.fromAsset(\'shaders/wave.frag\');\n\n'
                    '@override\n'
                    'void paint(Canvas canvas, Size size) {\n'
                    '  final shader = program.fragmentShader()\n'
                    '    ..setFloat(0, time)\n'
                    '    ..setFloat(1, size.width)\n'
                    '    ..setFloat(2, size.height);\n'
                    '  canvas.drawRect(Offset.zero & size, Paint()..shader = shader);\n'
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
