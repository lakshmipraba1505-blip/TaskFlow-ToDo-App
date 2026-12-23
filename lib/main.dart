
import 'package:flutter/material.dart';

void main() {
  runApp(const TaskFlowApp());
}

// ================= TASK MODEL =================

class Task {
  String id;
  String title;
  String description;
  String category;
  DateTime dueDate;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.dueDate,
    this.isCompleted = false,
  });
}

// ================= APP THEME =================

const Color primaryBlue = Color(0xFF356AE6);
const Color backgroundColor = Color(0xFFF5F7FC);

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TASKFLOW',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
    );
  }
}

// ================= MAIN SCREEN =================

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  String selectedCategory = 'All';

  final List<Task> tasks = [];

  void addNewTask() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTaskScreen(),
      ),
    );

    if (result != null) {
      setState(() {
        tasks.add(result);
      });
    }
  }

  void updateTask(Task updatedTask) {
    setState(() {
      final index = tasks.indexWhere(
            (task) => task.id == updatedTask.id,
      );

      if (index != -1) {
        tasks[index] = updatedTask;
      }
    });
  }

  void deleteTask(String id) {
    setState(() {
      tasks.removeWhere((task) => task.id == id);
    });
  }

  void toggleTask(Task task) {
    setState(() {
      task.isCompleted = !task.isCompleted;
    });
  }

  void openTaskDetails(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetailsScreen(
          task: task,
          onUpdate: updateTask,
          onDelete: deleteTask,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        tasks: tasks,
        selectedCategory: selectedCategory,
        onAdd: addNewTask,
        onTaskTap: openTaskDetails,
        onToggle: toggleTask,
        onCategoryChanged: (category) {
          setState(() {
            selectedCategory = category;
          });
        },
      ),

      CategoryScreen(
        tasks: tasks,
        onCategoryTap: (category) {
          setState(() {
            selectedCategory = category;
            selectedIndex = 0;
          });
        },
      ),

      CompletedScreen(
        tasks: tasks,
        onTaskTap: openTaskDetails,
        onToggle: toggleTask,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),

      floatingActionButton: selectedIndex == 0
          ? FloatingActionButton(
        onPressed: addNewTask,
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      )
          : null,

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            label: 'Completed',
          ),
        ],
      ),
    );
  }
}

// ================= HOME SCREEN =================

class HomeScreen extends StatelessWidget {
  final List<Task> tasks;
  final String selectedCategory;
  final VoidCallback onAdd;
  final Function(Task) onTaskTap;
  final Function(Task) onToggle;
  final Function(String) onCategoryChanged;

  const HomeScreen({
    super.key,
    required this.tasks,
    required this.selectedCategory,
    required this.onAdd,
    required this.onTaskTap,
    required this.onToggle,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pendingTasks =
    tasks.where((task) => !task.isCompleted).toList();

    final completedCount =
        tasks.where((task) => task.isCompleted).length;

    final categories = [
      'All',
      'Work',
      'Personal',
      'Study',
      'Shopping',
    ];

    final filteredTasks = pendingTasks.where((task) {
      return selectedCategory == 'All' ||
          task.category == selectedCategory;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello there 👋',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20243A),
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  "Let's organize your day!",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const CircleAvatar(
              radius: 25,
              backgroundColor: Color(0xFFE5EDFF),
              child: Icon(
                Icons.person,
                color: primaryBlue,
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        // Productivity Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: primaryBlue,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Productivity',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  statItem('Total Tasks', tasks.length),
                  statItem('Pending', pendingTasks.length),
                  statItem('Completed', completedCount),
                ],
              ),

              const SizedBox(height: 20),

              LinearProgressIndicator(
                value: tasks.isEmpty
                    ? 0
                    : completedCount / tasks.length,
                backgroundColor: Colors.white30,
                color: Colors.white,
                minHeight: 7,
                borderRadius: BorderRadius.circular(10),
              ),

              const SizedBox(height: 10),

              const Text(
                'Keep moving towards your goals!',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        const Text(
          "Today's Tasks",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        // Category Filters
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) =>
            const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected =
                  selectedCategory == category;

              return ChoiceChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (_) {
                  onCategoryChanged(category);
                },
                selectedColor: primaryBlue,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        // Task List
        if (filteredTasks.isEmpty)
          emptyState(
            Icons.task_alt,
            'No pending tasks!',
            'Add a task to get started.',
          )
        else
          ...filteredTasks.map(
                (task) => TaskCard(
              task: task,
              onTap: () => onTaskTap(task),
              onToggle: () => onToggle(task),
            ),
          ),

        const SizedBox(height: 80),
      ],
    );
  }
}

// ================= STATISTICS WIDGET =================

Widget statItem(String title, int value) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '$value',
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      Text(
        title,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 11,
        ),
      ),
    ],
  );
}

// ================= TASK CARD =================

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        leading: Checkbox(
          value: task.isCompleted,
          activeColor: primaryBlue,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${task.category} • ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}

// ================= ADD / EDIT TASK SCREEN =================

class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({
    super.key,
    this.task,
  });

  @override
  State<AddTaskScreen> createState() =>
      _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController descriptionController;

  String category = 'Work';
  late DateTime dueDate;

  final categories = [
    'Work',
    'Personal',
    'Study',
    'Shopping',
  ];

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.task?.title ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    category = widget.task?.category ?? 'Work';
    dueDate = widget.task?.dueDate ?? DateTime.now();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );

    if (selectedDate != null) {
      setState(() {
        dueDate = selectedDate;
      });
    }
  }

  void saveTask() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final newTask = Task(
      id: widget.task?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      category: category,
      dueDate: dueDate,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    Navigator.pop(context, newTask);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'Add New Task'),
        backgroundColor: backgroundColor,
      ),

      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Task Title',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            TextFormField(
              controller: titleController,
              decoration: inputDecoration(
                'Enter task title',
                Icons.edit_note,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title';
                }
                return null;
              },
            ),

            const SizedBox(height: 22),

            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            TextFormField(
              controller: descriptionController,
              maxLines: 4,
              decoration: inputDecoration(
                'Enter task description',
                Icons.description_outlined,
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: category,
              decoration: inputDecoration(
                'Select category',
                Icons.category_outlined,
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    category = value;
                  });
                }
              },
            ),

            const SizedBox(height: 22),

            const Text(
              'Due Date',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            InkWell(
              onTap: pickDate,
              child: Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: primaryBlue,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${dueDate.day}/${dueDate.month}/${dueDate.year}',
                    ),
                    const Spacer(),
                    const Icon(Icons.edit_calendar),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 35),

            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: saveTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  isEditing ? 'Update Task' : 'Save Task',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= INPUT DECORATION =================

InputDecoration inputDecoration(String hint, IconData icon) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, color: primaryBlue),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: primaryBlue,
        width: 1.5,
      ),
    ),
  );
}

// ================= CATEGORY SCREEN =================

class CategoryScreen extends StatelessWidget {
  final List<Task> tasks;
  final Function(String) onCategoryTap;

  const CategoryScreen({
    super.key,
    required this.tasks,
    required this.onCategoryTap,
  });

  static const categories = [
    'Work',
    'Personal',
    'Study',
    'Shopping',
  ];

  static const icons = [
    Icons.work_outline,
    Icons.person_outline,
    Icons.school_outlined,
    Icons.shopping_bag_outlined,
  ];

  static const colors = [
    Color(0xFF356AE6),
    Colors.purple,
    Colors.orange,
    Colors.teal,
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Categories',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Organize your tasks by category.',
          style: TextStyle(color: Colors.grey),
        ),

        const SizedBox(height: 25),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) {
            final name = categories[index];

            final count = tasks
                .where((task) =>
            task.category == name &&
                !task.isCompleted)
                .length;

            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => onCategoryTap(name),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      icons[index],
                      color: colors[index],
                      size: 32,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '$count pending tasks',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ================= TASK DETAILS SCREEN =================

class TaskDetailsScreen extends StatefulWidget {
  final Task task;
  final Function(Task) onUpdate;
  final Function(String) onDelete;

  const TaskDetailsScreen({
    super.key,
    required this.task,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<TaskDetailsScreen> createState() =>
      _TaskDetailsScreenState();
}

class _TaskDetailsScreenState
    extends State<TaskDetailsScreen> {
  late Task task;

  @override
  void initState() {
    super.initState();
    task = widget.task;
  }

  Future<void> editTask() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(task: task),
      ),
    );

    if (result != null) {
      setState(() {
        task = result;
      });

      widget.onUpdate(task);
    }
  }

  Future<void> deleteTask() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text(
          'Are you sure you want to delete this task?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      widget.onDelete(task.id);
      Navigator.pop(context);
    }
  }

  void toggleCompletion() {
    setState(() {
      task.isCompleted = !task.isCompleted;
    });

    widget.onUpdate(task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        backgroundColor: backgroundColor,
        actions: [
          IconButton(
            onPressed: deleteTask,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE5EDFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                task.category,
                style: const TextStyle(
                  color: primaryBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              task.title,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Description',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              task.description.isEmpty
                  ? 'No description added.'
                  : task.description,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                const Icon(
                  Icons.calendar_month,
                  color: primaryBlue,
                ),
                const SizedBox(width: 12),
                Text(
                  'Due: ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: primaryBlue,
                ),
                const SizedBox(width: 12),
                Text(
                  task.isCompleted ? 'Completed' : 'Pending',
                ),
              ],
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: toggleCompletion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  task.isCompleted
                      ? 'Mark as Pending'
                      : 'Mark as Completed',
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: editTask,
                icon: const Icon(Icons.edit),
                label: const Text('Edit Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= COMPLETED SCREEN =================

class CompletedScreen extends StatelessWidget {
  final List<Task> tasks;
  final Function(Task) onTaskTap;
  final Function(Task) onToggle;

  const CompletedScreen({
    super.key,
    required this.tasks,
    required this.onTaskTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final completedTasks =
    tasks.where((task) => task.isCompleted).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Completed Tasks',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Your achievements so far!',
          style: TextStyle(color: Colors.grey),
        ),

        const SizedBox(height: 25),

        if (completedTasks.isEmpty)
          emptyState(
            Icons.emoji_events_outlined,
            'No completed tasks yet!',
            'Complete your first task to see it here.',
          )
        else
          ...completedTasks.map(
                (task) => TaskCard(
              task: task,
              onTap: () => onTaskTap(task),
              onToggle: () => onToggle(task),
            ),
          ),
      ],
    );
  }
}

// ================= EMPTY STATE =================

Widget emptyState(
    IconData icon,
    String title,
    String subtitle,
    ) {
  return Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Icon(
          icon,
          size: 48,
          color: primaryBlue,
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}