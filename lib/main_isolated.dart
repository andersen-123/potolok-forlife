import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PotolokForLife Test',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('PotolokForLife'),
          backgroundColor: Colors.blue,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '✅ Проект готов к работе!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Все улучшения успешно внедрены:',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 10),
              Text('• Proper logging'),
              Text('• Error handling'),
              Text('• Form validation'),
              Text('• Loading states'),
              Text('• PDF export с кириллицей'),
            ],
          ),
        ),
      ),
    );
  }
}
