import 'package:flutter/material.dart';

class Day77LessonView extends StatefulWidget {
  const Day77LessonView({super.key});
  @override
  State<Day77LessonView> createState() => _Day77LessonViewState();
}

class _Day77LessonViewState extends State<Day77LessonView> {
  int _selectedApproach = 0;
  static const _approaches = ['On-Device TFLite', 'Cloud Gemini API', 'Hybrid Approach'];
  static const _approachDescs = [
    '✅ Offline · ✅ Low latency · ✅ Privacy\n❌ Limited model size · ❌ No LLM capability\nBest for: real-time camera, barcode, face detection.',
    '✅ Powerful LLM · ✅ Always up-to-date · ✅ Multi-modal\n❌ Needs network · ❌ API costs · ❌ Latency\nBest for: chat, summarization, code generation.',
    'Use TFLite for real-time processing (camera, barcode).\nUse Gemini for complex reasoning (chat, summarize).\nBest of both worlds — offline-capable with cloud intelligence.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 77 · AI/ML in Flutter')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(color: const Color(0xFF1A1A2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('🤖 On-Device & Cloud AI/ML', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 8),
          Text('• TFLite Flutter: run TensorFlow Lite models on-device\n• ML Kit: face detection, barcode scanning, text OCR\n• Gemini API: cloud LLM for chat & summarization\n• On-device vs Cloud: latency, privacy, model size\n• Image classification: camera → preprocess → infer\n• Prompt engineering: system instructions & few-shot', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('⚖️ On-Device vs Cloud Decision', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_approaches.length, (i) {
            final selected = i == _selectedApproach;
            return ChoiceChip(label: Text(_approaches[i]), selected: selected, selectedColor: const Color(0xFF0175C2), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedApproach = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.indigo.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_approachDescs[_selectedApproach], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('🔄 ML Pipeline Steps', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          SizedBox(height: 8),
          Text('1️⃣ Capture Image (camera plugin)\n2️⃣ Preprocess (resize 224×224, normalize)\n3️⃣ Run TFLite Model (Interpreter.run)\n4️⃣ Post-process Scores (sort by confidence)\n5️⃣ Display Top-3 Labels', style: TextStyle(fontSize: 13, height: 1.6)),
        ]))),
        const SizedBox(height: 16),
        Card(color: const Color(0xFF1E1E2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📋 TFLite Image Classification', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 10),
          SelectableText('final interpreter = await Interpreter.fromAsset(\n  \'assets/mobilenet_v2.tflite\',\n);\nfinal input = preprocessImage(cameraImage);\nfinal output = List.filled(1001, 0.0)\n    .reshape([1, 1001]);\n\ninterpreter.run(input, output);\n\nfinal top3 = output[0].asMap().entries\n    .toList()\n  ..sort((a, b) => b.value.compareTo(a.value))\n  ..take(3);', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent, height: 1.5)),
        ]))),
        const SizedBox(height: 24),
      ]),
    );
  }
}
