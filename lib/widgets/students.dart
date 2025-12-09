import 'package:flutter/material.dart';
import '../models/student.dart';

// --- StudentItem залишається без змін ---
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
    // Кольори карток як на скріншоті
    final bgColor = student.gender == Gender.male
        ? const Color(0xFF26466D) // Синій для хлопців
        : const Color(0xFF752B3E); // Червоний/Рожевий для дівчат

    final iconColor = student.gender == Gender.male
        ? Colors.blue.shade200
        : Colors.pink.shade200;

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
                color: Colors.white, // Білий текст
              ),
            ),
            Row(
              children: [
                Icon(departmentIcons[student.department], color: iconColor),
                const SizedBox(width: 8),
                Text(
                  student.grade.toString(),
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- StudentsList (Тепер це просто список, а не екран) ---

class StudentsList extends StatelessWidget {
  const StudentsList({
    super.key,
    required this.students,
    required this.onRemoveStudent,
    required this.onEditStudent,
  });

  final List<Student> students;
  final void Function(Student student) onRemoveStudent;
  final void Function(Student student) onEditStudent;

  @override
  Widget build(BuildContext context) {
    if (students.isEmpty) {
      return const Center(
        child: Text('Студентів ще немає. Додайте когось!', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];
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
            onRemoveStudent(student);
          },
          child: StudentItem(
            student: student,
            onEditStudent: onEditStudent,
          ),
        );
      },
    );
  }
}