import 'package:flutter/material.dart';

import '../domain/skill.dart';

/// Visual styling lives in presentation so the domain stays free of Flutter.
extension RoadmapPhaseStyle on RoadmapPhase {
  IconData get icon => switch (this) {
    RoadmapPhase.dart => Icons.code,
    RoadmapPhase.ui => Icons.palette,
    RoadmapPhase.stateAndNetworking => Icons.sync_alt,
    RoadmapPhase.backendAndStorage => Icons.storage,
    RoadmapPhase.architecture => Icons.account_tree,
    RoadmapPhase.portfolio => Icons.work,
  };

  Color get color => switch (this) {
    RoadmapPhase.dart => Colors.blue,
    RoadmapPhase.ui => Colors.teal,
    RoadmapPhase.stateAndNetworking => Colors.orange,
    RoadmapPhase.backendAndStorage => Colors.amber,
    RoadmapPhase.architecture => Colors.purple,
    RoadmapPhase.portfolio => Colors.green,
  };

  String get dayRange {
    final days = skillsIn(this).map((s) => s.day).whereType<int>();
    return days.isEmpty ? 'Portfolio milestones' : describeDays(days);
  }
}
