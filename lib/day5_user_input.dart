/// DAY 5: User Input, Text Fields, Forms & Validation
/// Reference guide — the live lesson runs in the Flutter app (main.dart)
/// Run: flutter run -d chrome
library;

// ============================================================
// KEY CONCEPTS FOR DAY 5
// ============================================================
//
// 1. TextField vs TextFormField
//    - TextField: Basic user text input. Used for quick searches, unvalidated fields.
//    - TextFormField: Special form field wrapped with Form functionality. Supports validators, saving states, auto-validating.
//
// 2. TextEditingController
//    - Used to control the text inside fields.
//    - Can read text values, pre-populate text values, and clear inputs programmatically.
//    - MUST BE DISPOSED in your State's dispose() method to prevent memory leaks!
//
//    late TextEditingController _controller;
//    @override
//    void initState() {
//      super.initState();
//      _controller = TextEditingController();
//    }
//    @override
//    void dispose() {
//      _controller.dispose(); // crucial!
//      super.dispose();
//    }
//
// 3. Form & GlobalKey<FormState>
//    - A Form is used to validate multiple inputs collectively.
//    - Trigger validation: `if (_formKey.currentState!.validate())`
//
// 4. InputDecorations
//    - Style your input fields using `decoration: InputDecoration(...)`.
//    - Add borders (OutlineInputBorder), prefix/suffix icons, helper texts, and custom colors.

void main() {
  print('========================================');
  print('📚 DAY 5: USER INPUT & FORM VALIDATION');
  print('========================================\n');

  print('This file is a REFERENCE GUIDE.');
  print('Open lib/screens/day5_lesson.dart to see form validators and controllers in action.');
  print('');
  print('Key check items for securing a job:');
  print('  1. Always dispose TextEditingControllers.');
  print('  2. Never submit unvalidated text input to APIs.');
  print('  3. Use regex pattern checking for emails and phone numbers.');
  print('');
  print('========================================');
}
