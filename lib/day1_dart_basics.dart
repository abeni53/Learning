/// Day 1: Dart Fundamentals & Null Safety Practice
/// Run this file using command: dart run lib/day1_dart_basics.dart
library;

void main() {
  print('========================================');
  print('🚀 DAY 1: DART CORE FUNDAMENTALS');
  print('========================================\n');

  // 1. Variables & Types
  String developerName = 'Future Flutter Developer';
  int daysToMastery = 90;
  double targetSalaryK = 85.5; // in $k/year
  bool isEnthusiastic = true;

  print('👨‍💻 Developer: $developerName');
  print('⏱️ Target Timeframe: $daysToMastery days');
  print('🎯 Target Salary: \$${targetSalaryK}k/yr');
  print('🔥 Ready: $isEnthusiastic\n');

  // 2. Null Safety (Crucial for Flutter!)
  // String cannot be null, but String? CAN be null.
  String? githubUsername;

  // Use null-aware operator (??) to provide a fallback default:
  String displayGithub = githubUsername ?? 'Not connected yet';
  print('🐙 GitHub Status: $displayGithub');

  githubUsername = 'flutter_pro';
  print('🐙 GitHub Status (Updated): ${githubUsername.toUpperCase()}\n');

  // 3. Collections & Functional methods
  List<String> skillsToLearn = [
    'Dart Core',
    'Flutter Widgets',
    'State Management (Riverpod/BLoC)',
    'REST APIs & Dio',
    'Clean Architecture',
  ];

  print('📌 Essential Skills List:');
  for (var i = 0; i < skillsToLearn.length; i++) {
    print('   ${i + 1}. ${skillsToLearn[i]}');
  }

  // Filter skills containing "State" using .where()
  var stateSkills = skillsToLearn
      .where((skill) => skill.contains('State'))
      .toList();
  print('\n⚡ State Related Skills: $stateSkills\n');

  // 4. OOP Demo - Creating a Developer profile
  final dev = FlutterDev(
    name: 'Alex',
    yearsOfExp: 0,
    targetRole: 'Junior Flutter Developer',
  );

  dev.printProfile();
  dev.learnNewSkill('Dart Null Safety');
  dev.printProfile();

  String? userCity;
  print(userCity ?? 'User city is not set yet.');
  print('\n========================================');
  print('🎉 Day 1 Basics Loaded Successfully!');
  print('========================================');
}

/// A simple class demonstrating OOP and Constructor parameters
class FlutterDev {
  final String name;
  int yearsOfExp;
  final String targetRole;
  final List<String> masteredSkills;

  // Constructor with required named parameters
  FlutterDev({
    required this.name,
    required this.yearsOfExp,
    required this.targetRole,
    List<String>? initialSkills,
  }) : masteredSkills = initialSkills ?? ['HTML/CSS/JS Basics'];

  void learnNewSkill(String skill) {
    masteredSkills.add(skill);
    print('✅ Added new skill: $skill!');
  }

  void printProfile() {
    print('\n--- Developer Profile ---');
    print('Name: $name');
    print('Target Role: $targetRole');
    print('Experience: $yearsOfExp years');
    print('Skills: ${masteredSkills.join(', ')}');
  }

  void celebrateBirthday() {
    yearsOfExp += 1;
    print('🎉 Happy Birthday! $name now has $yearsOfExp years of experience.');
  }
}
