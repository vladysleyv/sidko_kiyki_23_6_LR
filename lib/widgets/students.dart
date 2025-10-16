import 'package:flutter/material.dart';

enum Department { finance, law, it, medical }

enum Gender { male, female }

class Student {
  final String firstName;
  final String lastName;
  final Department department;
  final int grade;
  final Gender gender;

  const Student({
    required this.firstName,
    required this.lastName,
    required this.department,
    required this.grade,
    required this.gender,
  });
}

final Map<Department, IconData> departmentIcons = {
  Department.finance: Icons.attach_money,
  Department.law: Icons.gavel,
  Department.it: Icons.computer,
  Department.medical: Icons.local_hospital,
};

class StudentsScreen extends StatelessWidget {
  const StudentsScreen({super.key});

  final List<Student> students = const [
    Student(
      firstName: 'Олег',
      lastName: 'Буг',
      department: Department.finance,
      grade: 85,
      gender: Gender.male,
    ),
    Student(
      firstName: 'Владислав',
      lastName: 'Сідько',
      department: Department.law,
      grade: 92,
      gender: Gender.male,
    ),
    Student(
      firstName: 'Тарас',
      lastName: 'Поливяний',
      department: Department.it,
      grade: 78,
      gender: Gender.male,
    ),
    Student(
      firstName: 'Настя',
      lastName: 'Нємченко',
      department: Department.medical,
      grade: 95,
      gender: Gender.female,
    ),
    Student(
      firstName: 'Олена',
      lastName: 'Борщ',
      department: Department.law, 
      grade: 88,
      gender: Gender.female,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Students'),
      ),
      body: ListView.builder(
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];

       
          final bgColor = student.gender == Gender.male
              ? Colors.lightBlue.shade100
              : Colors.pink.shade100;

          return Container(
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
          );
        },
      ),
    );
  }
}
