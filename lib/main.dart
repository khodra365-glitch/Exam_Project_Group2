import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  DatabaseHelper db = DatabaseHelper();
  await db.initDatabase();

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
  DatabaseHelper db = DatabaseHelper();

  List<Map<String, dynamic>> goals = [];
  bool isLoading = true;

  double get totalHours {
    return goals.fold(0.0, (sum, goal) {
      return sum + (goal['hours'] as num).toDouble();
    });
  }

  int get completedGoals {
    return goals.where((goal) => goal['done'] == true).length;
  }

  int get remainingGoals {
    return goals.where((goal) => goal['done'] == false).length;
  }

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  void loadGoals() async {
    List<Map<String, dynamic>> savedGoals = await db.getGoals();

    if (!mounted) return;

    setState(() {
      goals = savedGoals;
      isLoading = false;
    });
  }

  void toggleGoal(int index, bool? value) async {
    bool done = value ?? false;
    int id = goals[index]['id'];

    await db.updateGoal(id, done);

    if (!mounted) return;

    setState(() {
      goals[index]['done'] = done;
    });
  }

  void deleteGoal(int index) async {
    int id = goals[index]['id'];

    await db.deleteGoal(id);

    if (!mounted) return;

    setState(() {
      goals.removeAt(index);
    });
  }

  void addGoal() async {
    final Map<String, dynamic>? newGoal =
        await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddGoalScreen(),
      ),
    );

    if (newGoal != null) {
      int id = await db.insertGoal(newGoal);
      newGoal['id'] = id;

      if (!mounted) return;

      setState(() {
        goals.add(newGoal);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Study Planner'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 52, 0, 165),
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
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

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : goals.isEmpty
                      ? const Center(
                          child: Text(
                            'No study goals. Add a new goal!',
                          ),
                        )
                      : ListView.builder(
                          itemCount: goals.length,
                          itemBuilder: (context, index) {
                            var goal = goals[index];
                            bool done = goal['done'];

                            double hours =
                                (goal['hours'] as num).toDouble();

                            return Card(
                              child: ListTile(
                                leading: Checkbox(
                                  value: done,
                                  onChanged: (value) {
                                    toggleGoal(index, value);
                                  },
                                ),

                                title: Text(
                                  goal['subject'],
                                  style: TextStyle(
                                    decoration: done
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    color: done ? Colors.grey : null,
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

      floatingActionButton: FloatingActionButton(
        onPressed: addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}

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
        padding: const EdgeInsets.all(8),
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

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final subjectController = TextEditingController();
  final hoursController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  void saveGoal() {
    if (formKey.currentState!.validate()) {
      String subject = subjectController.text.trim();
      double hours = double.parse(hoursController.text.trim());

      Navigator.pop(context, {
        'subject': subject,
        'hours': hours,
        'done': false,
      });
    }
  }

  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Study Goal'),
        backgroundColor: const Color.fromARGB(255, 52, 0, 165),
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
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