import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sidko_kiyki_23_6/widgets/new_student.dart';
import 'package:sidko_kiyki_23_6/widgets/students.dart';
import 'package:sidko_kiyki_23_6/widgets/departments.dart';
import '../models/student.dart';

class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int _selectedPageIndex = 1; // Починаємо з вкладки Students (як на фото)
  List<Student> _registeredStudents = [];
  var _isLoading = true;
  String? _error;

  // ВАШЕ ПОСИЛАННЯ (Залиште те, що працювало)
  final String _baseUrl = 'https://students-16e8f-default-rtdb.firebaseio.com/students-list.json';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  void _selectPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  // --- ЛОГІКА FIREBASE ---

  void _loadStudents() async {
    try {
      final url = Uri.parse(_baseUrl);
      final response = await http.get(url);

      if (response.statusCode >= 400) {
        setState(() {
          _error = 'Failed to fetch data.';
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
        _error = 'Something went wrong!';
        _isLoading = false;
      });
    }
  }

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
       setState(() { _isLoading = false; });
    }
  }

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
      final url = Uri.parse(_baseUrl.replaceFirst('.json', '/${student.id}.json'));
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
        setState(() { _isLoading = false; });
    }
  }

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
        final url = Uri.parse(_baseUrl.replaceFirst('.json', '/${student.id}.json'));
        http.delete(url);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ЗМІНА ТУТ: Ми передаємо список студентів у DepartmentsScreen
    Widget activePage = DepartmentsScreen(students: _registeredStudents);
    var activePageTitle = 'Departments';

    // Якщо обрана вкладка Students
    if (_selectedPageIndex == 1) {
      activePageTitle = 'Students';
      if (_isLoading) {
        activePage = const Center(child: CircularProgressIndicator());
      } else if (_error != null) {
        activePage = Center(child: Text(_error!, style: const TextStyle(color: Colors.white)));
      } else {
        // Передаємо список і функції у віджет списку
        activePage = StudentsList(
          students: _registeredStudents,
          onRemoveStudent: _removeStudent,
          onEditStudent: _editStudent,
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(activePageTitle),
        actions: [
          // Кнопка "+" показується тільки на вкладці Students
          if (_selectedPageIndex == 1)
            IconButton(
              onPressed: _addStudent,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: activePage,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedPageIndex,
        onTap: _selectPage,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.book), // Іконка Departments
            label: 'Departments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person), // Іконка Students
            label: 'Students',
          ),
        ],
      ),
    );
  }
}