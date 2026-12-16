import 'package:flutter/material.dart';

void main() {
  runApp(const StudyPlannerApp());
}

// STATIC: Main application widget
class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',
      // STATIC: Main screen
      home: const StudyPlannerHome(),
    );
  }
}

// STATIC: Study planner home screen
class StudyPlannerHome extends StatelessWidget {
  const StudyPlannerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: App bar
      appBar: AppBar(
        title: const Center(
          child: Text('My Study Planner'),
        ),
        backgroundColor: const Color.fromARGB(255, 52, 0, 165),
        foregroundColor: Colors.white,
      ),

      // STATIC: Heading and hard-coded study goal cards
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Study Goals',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                title: const Text('DBMS'),
                subtitle: const Text('Study time: 2 hours'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('DCF'),
                subtitle: const Text('Study time: 1.5 hours'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Mobile App Development'),
                subtitle: const Text('Study time: 1 hour'),
              ),
            ),
          ],
        ),
      ),

      // STATIC: Floating action button (no action yet)
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
