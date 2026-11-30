import 'package:flutter/material.dart';
import 'bottom_navbar.dart';
import 'input_validation.dart';
import 'input_form.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo Pertemuan 6',
      theme: ThemeData(
        useMaterial3: false,
      ),
      home: const DynamicBottomNavbar(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// LATIHAN INPUT WIDGET (TextField, Switch, Radio, Checkbox)
class MyInput extends StatefulWidget {
  const MyInput({super.key});

  @override
  State<MyInput> createState() => MyInputState();
}

class MyInputState extends State<MyInput> {
  // Controller untuk TextField
  final TextEditingController _controller = TextEditingController();

  // Variabel untuk Switch, Radio, dan Checkbox
  bool lightOn = false;
  String? language;
  bool agree = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Method untuk menampilkan SnackBar pilihan Radio / Checkbox
  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Widget Latihan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A. TextField
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Write your name here...',
                labelText: 'Your Name',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text('Submit'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      content: Text('Hello, ${_controller.text}'),
                    );
                  },
                );
              },
            ),
            const Divider(height: 40),

            // C. Switch
            SwitchListTile(
              title: const Text('Light Status'),
              value: lightOn,
              onChanged: (bool value) {
                setState(() {
                  lightOn = value;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(lightOn ? 'Light On' : 'Light Off'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
            const Divider(height: 40),

            // D. Radio
            const Text('Choose Language:', style: TextStyle(fontWeight: FontWeight.bold)),
            RadioListTile<String>(
              title: const Text('Dart'),
              value: 'Dart',
              groupValue: language,
              onChanged: (String? value) {
                setState(() {
                  language = value;
                  _showSnackbar('Selected: $value');
                });
              },
            ),
            RadioListTile<String>(
              title: const Text('Kotlin'),
              value: 'Kotlin',
              groupValue: language,
              onChanged: (String? value) {
                setState(() {
                  language = value;
                  _showSnackbar('Selected: $value');
                });
              },
            ),
            RadioListTile<String>(
              title: const Text('Swift'),
              value: 'Swift',
              groupValue: language,
              onChanged: (String? value) {
                setState(() {
                  language = value;
                  _showSnackbar('Selected: $value');
                });
              },
            ),
            const Divider(height: 40),

            // E. Checkbox
            CheckboxListTile(
              title: const Text('Agree / Disagree'),
              value: agree,
              onChanged: (bool? value) {
                setState(() {
                  agree = value!;
                  _showSnackbar(agree ? 'Agreement Accepted' : 'Agreement Cancelled');
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
      ),
    );
  }
}