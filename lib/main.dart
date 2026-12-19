import 'package:material_ui/material_ui.dart';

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
class StudyPlannerHome extends StatefulWidget {
  const StudyPlannerHome({super.key});

  @override
  State<StudyPlannerHome> createState() => _StudyPlannerHomeState();
}

class _StudyPlannerHomeState extends State<StudyPlannerHome> {
  // LOGIC: Goal data is stored as a list of maps.
  final List<Map<String, dynamic>> _goals = [
    {'subject': 'DBMS', 'hours': 2.0, 'done': false},
    {'subject': 'DCF', 'hours': 1.5, 'done': false},
    {'subject': 'Mobile App Development', 'hours': 1.0, 'done': false},
  ];

  // LOGIC: Mark a goal complete or incomplete.
  void _toggleGoal(int index, bool? isDone) {
    setState(() {
      _goals[index]['done'] = isDone ?? false;
    });
  }

  // LOGIC: Remove a goal from the list.
  void _deleteGoal(int index) {
    setState(() {
      _goals.removeAt(index);
    });
  }

  // LOGIC: Add the sample goal requested for this phase.
  void _addSampleGoal() {
    setState(() {
      _goals.add({'subject': 'New Study Goal', 'hours': 1.0, 'done': false});
    });
  }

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

      // STATIC: Heading and list-driven study goal cards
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
            Expanded(
              child: ListView.builder(
                itemCount: _goals.length,
                itemBuilder: (context, index) {
                  final goal = _goals[index];
                  final bool isDone = goal['done'] as bool;
                  final double hours = (goal['hours'] as num).toDouble();

                  return Card(
                    child: ListTile(
                      leading: Checkbox(
                        value: isDone,
                        // CONNECTION: Checkbox taps update goal state.
                        onChanged: (value) => _toggleGoal(index, value),
                      ),
                      title: Text(
                        goal['subject'] as String,
                        style: TextStyle(
                          decoration: isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: isDone ? Colors.grey : null,
                        ),
                      ),
                      subtitle: Text('Study time: $hours hours'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete goal',
                        // CONNECTION: Delete taps remove the selected goal.
                        onPressed: () => _deleteGoal(index),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // CONNECTION: The floating action button adds a sample goal.
      floatingActionButton: FloatingActionButton(
        onPressed: _addSampleGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}
