import 'package:flutter/material.dart';
import '../models/student.dart';

String departmentToString(Department department) {
  return department.toString().split('.').last;
}

String genderToString(Gender gender) {
  return gender.toString().split('.').last;
}

class NewStudent extends StatefulWidget {
  const NewStudent({
    super.key,
    this.studentToEdit,
  });

  final Student? studentToEdit;

  @override
  State<NewStudent> createState() => _NewStudentState();
}

class _NewStudentState extends State<NewStudent> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _gradeController = TextEditingController();

  late Department _selectedDepartment;
  late Gender _selectedGender;

  @override
  void initState() {
    super.initState();
    if (widget.studentToEdit != null) {
      _firstNameController.text = widget.studentToEdit!.firstName;
      _lastNameController.text = widget.studentToEdit!.lastName;
      _gradeController.text = widget.studentToEdit!.grade.toString();
      _selectedDepartment = widget.studentToEdit!.department;
      _selectedGender = widget.studentToEdit!.gender;
    } else {
      _selectedDepartment = Department.finance;
      _selectedGender = Gender.male;
    }
  }

  void _submitStudentData() {
    final enteredGrade = int.tryParse(_gradeController.text);
    final gradeIsInvalid = enteredGrade == null || enteredGrade < 0 || enteredGrade > 100;

    if (_firstNameController.text.trim().isEmpty ||
        _lastNameController.text.trim().isEmpty ||
        gradeIsInvalid) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Некоректний ввід'),
          content: const Text(
              'Будь ласка, переконайтеся, що всі поля заповнені, а оцінка знаходиться в діапазоні від 0 до 100.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('ОК'),
            ),
          ],
        ),
      );
      return;
    }

    // ПОВЕРТАЄМО MAP (Дані), а не об'єкт Student
    Navigator.pop(context, {
      'firstName': _firstNameController.text.trim(),
      'lastName': _lastNameController.text.trim(),
      'department': _selectedDepartment,
      'grade': enteredGrade,
      'gender': _selectedGender,
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _gradeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardSpace = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 48, 16, keyboardSpace + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _firstNameController,
                    maxLength: 50,
                    decoration: const InputDecoration(labelText: 'Ім\'я'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _lastNameController,
                    maxLength: 50,
                    decoration: const InputDecoration(labelText: 'Прізвище'),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _gradeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Оцінка (0-100)',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Department>(
                    decoration: const InputDecoration(labelText: 'Відділ'),
                    value: _selectedDepartment,
                    items: Department.values
                        .map(
                          (department) => DropdownMenuItem(
                            value: department,
                            child: Text(departmentToString(department)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedDepartment = value;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<Gender>(
                    decoration: const InputDecoration(labelText: 'Стать'),
                    value: _selectedGender,
                    items: Gender.values
                        .map(
                          (gender) => DropdownMenuItem(
                            value: gender,
                            child: Text(genderToString(gender)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedGender = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Скасувати'),
                ),
                ElevatedButton(
                  onPressed: _submitStudentData,
                  child: Text(
                      widget.studentToEdit != null ? 'Зберегти' : 'Додати'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}