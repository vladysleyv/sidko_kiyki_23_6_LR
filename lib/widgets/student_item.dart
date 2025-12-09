import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sidko_kiyki_23_6/widgets/new_student.dart';
import '../models/student.dart';

// --- StudentItem (Елемент списку) ---
class StudentItem extends StatelessWidget {
  const StudentItem({
    super.key,
    required this.student,
    required this.onEditStudent,
  });

  final Student student;
  final void Function(Student student) onEditStudent;

  @override
  Widget build(BuildContext context) {
    final bgColor = student.gender == Gender.male
        ? Colors.lightBlue.shade100
        : Colors.pink.shade100;

    return InkWell(
      onTap: () {
        onEditStudent(student);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${student.firstName} ${student.lastName}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              children: [
                Icon(departmentIcons[student.department]),
                const SizedBox(width: 8),
                Text(
                  student.grade.toString(),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- StudentsScreen (Головний екран) ---

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Student> _registeredStudents = [];
  var _isLoading = true;
  String? _error;

  // Ваше посилання на Firebase
  final String _baseUrl = 'https://students-16e8f-default-rtdb.firebaseio.com/students-list.json';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  // 1. GET: Завантаження
  void _loadStudents() async {
    try {
      final url = Uri.parse(_baseUrl);
      final response = await http.get(url);

      if (response.statusCode >= 400) {
        setState(() {
          _error = 'Failed to fetch data. Please try again later.';
          _isLoading = false;
        });
        return;
      }

      if (response.body == 'null') {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final Map<String, dynamic> listData = json.decode(response.body);
      final List<Student> loadedStudents = [];

      for (final item in listData.entries) {
        loadedStudents.add(
          Student(
            id: item.key,
            firstName: item.value['firstName'],
            lastName: item.value['lastName'],
            department: Department.values.firstWhere(
                (d) => d.toString() == item.value['department']),
            grade: item.value['grade'],
            gender: Gender.values.firstWhere(
                (g) => g.toString() == item.value['gender']),
          ),
        );
      }

      setState(() {
        _registeredStudents = loadedStudents;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = 'Something went wrong! Please try again later.';
        _isLoading = false;
      });
    }
  }

  // 2. POST: Додавання
  void _addStudent() async {
    final newStudentData = await showModalBottomSheet<Map<String, dynamic>>(
      useSafeArea: true,
      isScrollControlled: true,
      context: context,
      builder: (ctx) => const NewStudent(),
    );

    if (newStudentData == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final url = Uri.parse(_baseUrl);
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'firstName': newStudentData['firstName'],
          'lastName': newStudentData['lastName'],
          'department': newStudentData['department'].toString(),
          'grade': newStudentData['grade'],
          'gender': newStudentData['gender'].toString(),
        }),
      );

      final Map<String, dynamic> resData = json.decode(response.body);

      setState(() {
        _registeredStudents.add(
          Student(
            id: resData['name'],
            firstName: newStudentData['firstName'],
            lastName: newStudentData['lastName'],
            department: newStudentData['department'],
            grade: newStudentData['grade'],
            gender: newStudentData['gender'],
          ),
        );
        _isLoading = false;
      });
    } catch (error) {
       setState(() {
         _error = 'Failed to add student';
         _isLoading = false;
       });
    }
  }

  // 3. PUT: Редагування
  void _editStudent(Student student) async {
    final updatedData = await showModalBottomSheet<Map<String, dynamic>>(
      useSafeArea: true,
      isScrollControlled: true,
      context: context,
      builder: (ctx) => NewStudent(studentToEdit: student),
    );

    if (updatedData == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final url = Uri.parse(
          _baseUrl.replaceFirst('.json', '/${student.id}.json'));
      
      await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'firstName': updatedData['firstName'],
          'lastName': updatedData['lastName'],
          'department': updatedData['department'].toString(),
          'grade': updatedData['grade'],
          'gender': updatedData['gender'].toString(),
        }),
      );

      setState(() {
        final index = _registeredStudents.indexWhere((s) => s.id == student.id);
        _registeredStudents[index] = Student(
            id: student.id,
            firstName: updatedData['firstName'],
            lastName: updatedData['lastName'],
            department: updatedData['department'],
            grade: updatedData['grade'],
            gender: updatedData['gender'],
        );
        _isLoading = false;
      });
    } catch (error) {
        setState(() {
         _error = 'Failed to edit student';
         _isLoading = false;
       });
    }
  }

  // 4. DELETE + UNDO
  void _removeStudent(Student student) {
    final studentIndex = _registeredStudents.indexOf(student);

    setState(() {
      _registeredStudents.remove(student);
    });

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Text('Student ${student.firstName} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _registeredStudents.insert(studentIndex, student);
            });
          },
        ),
      ),
    ).closed.then((reason) {
      if (reason != SnackBarClosedReason.action) {
        _deleteStudentFromBackend(student);
      }
    });
  }

  Future<void> _deleteStudentFromBackend(Student student) async {
    final url = Uri.parse(_baseUrl.replaceFirst('.json', '/${student.id}.json'));
    try {
       await http.delete(url);
    } catch (e) {
       // Error handling
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget mainContent = const Center(
      child: Text('No students found. Start adding some!'),
    );

    if (_isLoading) {
      mainContent = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      mainContent = Center(child: Text(_error!));
    } else if (_registeredStudents.isNotEmpty) {
      mainContent = ListView.builder(
        itemCount: _registeredStudents.length,
        itemBuilder: (context, index) {
          final student = _registeredStudents[index];
          return Dismissible(
            key: ValueKey(student.id),
            background: Container(
              color: Theme.of(context).colorScheme.error.withOpacity(0.75),
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white, size: 40),
            ),
            direction: DismissDirection.endToStart,
            onDismissed: (direction) {
              _removeStudent(student);
            },
            child: StudentItem(
              student: student,
              onEditStudent: _editStudent,
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Students'),
        actions: [
          IconButton(
            onPressed: _addStudent,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: mainContent,
    );
  }
}