import 'package:flutter/material.dart';

void main() {
  runApp(const StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',
      home: const StudyPlannerHome(),
    );
  }
}

class StudyPlannerHome extends StatefulWidget {
  const StudyPlannerHome({super.key});

  @override
  State<StudyPlannerHome> createState() => _StudyPlannerHomeState();
}

class _StudyPlannerHomeState extends State<StudyPlannerHome> {

  // My study goals
  List<Map<String, dynamic>> goals = [
    {'subject': 'DBMS', 'hours': 2.0, 'done': false},
    {'subject': 'DCF', 'hours': 1.5, 'done': false},
    {'subject': 'Mobile App Development', 'hours': 1.0, 'done': false},
  ];

  // Calculate total hours
  double get totalHours {
    return goals.fold(0.0, (sum, goal) {
      return sum + (goal['hours'] as num).toDouble();
    });
  }

  // Count completed goals
  int get completedGoals {
    return goals.where((goal) {
      return goal['done'] == true;
    }).length;
  }

  // Count remaining goals
  int get remainingGoals {
    return goals.where((goal) {
      return goal['done'] == false;
    }).length;
  }

  // Change goal status
  void toggleGoal(int index, bool? value) {
    setState(() {
      goals[index]['done'] = value ?? false;
    });
  }

  // Delete goal
  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
  }

  // Open the add goal screen
  void addGoal() async {

    final newGoal = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddGoalScreen(),
      ),
    );

    if (newGoal != null) {
      setState(() {
        goals.add(newGoal);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // App bar
      appBar: AppBar(
        title: const Text('My Study Planner'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 52, 0, 165),
        foregroundColor: Colors.white,
      ),

      // Main screen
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

            const SizedBox(height: 10),

            // Statistics
            Row(
              children: [

                Expanded(
                  child: StatCard(
                    title: 'Total Hours',
                    value: totalHours.toStringAsFixed(1),
                  ),
                ),

                Expanded(
                  child: StatCard(
                    title: 'Completed',
                    value: completedGoals.toString(),
                  ),
                ),

                Expanded(
                  child: StatCard(
                    title: 'Remaining',
                    value: remainingGoals.toString(),
                  ),
                ),

              ],
            ),

            const SizedBox(height: 15),

            // Goals list
            Expanded(
              child: goals.isEmpty

                  ? const Center(
                      child: Text(
                        'No study goals. Add a new goal!',
                        style: TextStyle(fontSize: 16),
                      ),
                    )

                  : ListView.builder(
                      itemCount: goals.length,

                      itemBuilder: (context, index) {

                        var goal = goals[index];

                        bool isDone = goal['done'];
                        double hours = (goal['hours'] as num).toDouble();

                        return Card(
                          child: ListTile(

                            leading: Checkbox(
                              value: isDone,
                              onChanged: (value) {
                                toggleGoal(index, value);
                              },
                            ),

                            title: Text(
                              goal['subject'],
                              style: TextStyle(
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: isDone ? Colors.grey : null,
                              ),
                            ),

                            subtitle: Text(
                              'Study time: $hours hours',
                            ),

                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () {
                                deleteGoal(index);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // Add button
      floatingActionButton: FloatingActionButton(
        onPressed: addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}


// Statistics card
class StatCard extends StatelessWidget {

  final String title;
  final String value;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),

        child: Column(
          children: [

            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),

          ],
        ),
      ),
    );
  }
}


// Add Goal Screen
class AddGoalScreen extends StatefulWidget {

  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {

  // Controllers for text fields
  final subjectController = TextEditingController();
  final hoursController = TextEditingController();

  // Form key
  final formKey = GlobalKey<FormState>();

  // Save goal
  void saveGoal() {

    if (formKey.currentState!.validate()) {

      String subject = subjectController.text.trim();
      double hours = double.parse(hoursController.text.trim());

      // Return goal to home screen
      Navigator.pop(context, {
        'subject': subject,
        'hours': hours,
        'done': false,
      });
    }
  }

  // Dispose controllers
  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // App bar
      appBar: AppBar(
        title: const Text('Add Study Goal'),
        backgroundColor: const Color.fromARGB(255, 52, 0, 165),
        foregroundColor: Colors.white,
      ),

      // Form
      body: Padding(
        padding: const EdgeInsets.all(20.0),

        child: Form(
          key: formKey,

          child: Column(
            children: [

              const Text(
                'Create New Study Goal',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              // Subject name
              TextFormField(
                controller: subjectController,

                decoration: const InputDecoration(
                  labelText: 'Subject Name',
                  hintText: 'Enter subject name',
                  border: OutlineInputBorder(),
                ),

                validator: (value) {

                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter subject name';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Study hours
              TextFormField(
                controller: hoursController,

                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),

                decoration: const InputDecoration(
                  labelText: 'Study Hours',
                  hintText: 'Enter study hours',
                  border: OutlineInputBorder(),
                ),

                validator: (value) {

                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter study hours';
                  }

                  double? hours = double.tryParse(value.trim());

                  if (hours == null) {
                    return 'Please enter a valid number';
                  }

                  if (hours <= 0) {
                    return 'Hours must be greater than 0';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 25),

              // Save button
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: saveGoal,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(
                      255,
                      52,
                      0,
                      165,
                    ),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),

                  child: const Text('Save Goal'),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
