import 'package:http/http.dart' as http;
import 'dart:convert';

void main() async {
  print('Fetching user from randomuser.me...');
  try {
    final url = Uri.parse('https://randomuser.me/api/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final user = data['results'][0];
      
      final firstName = user['name']['first'] as String;
      final lastName = user['name']['last'] as String;
      final email = user['email'];
      
      print('SUCCESS!');
      print('Name: \$firstName \$lastName');
      print('Initials: \${firstName[0]}\${lastName[0]}');
      print('Email: \$email');
    } else {
      print('Error: API returned status \${response.statusCode}');
    }
  } catch (e) {
    print('Error: \$e');
  }
}
