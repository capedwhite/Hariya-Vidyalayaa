import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hariya Vidyalaya',
      home: Scaffold(
         backgroundColor: Colors.red,
        body: Center(
          child: Text('Connected ✓'),
        ),
      ),
    );
  }
}