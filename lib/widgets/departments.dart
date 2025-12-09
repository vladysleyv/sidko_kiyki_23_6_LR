import 'package:flutter/material.dart';
import '../models/student.dart';

class DepartmentsScreen extends StatelessWidget {
  const DepartmentsScreen({
    super.key,
    required this.students, // Отримуємо список студентів
  });

  final List<Student> students;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.9, 
        children: [
          _buildDepartmentCard(Department.finance, const Color(0xFF42A5F5)), 
          _buildDepartmentCard(Department.law, const Color(0xFFEF5350)),     
          _buildDepartmentCard(Department.it, const Color(0xFF26A69A)),      
          _buildDepartmentCard(Department.medical, const Color(0xFFAB47BC)), 
        ],
      ),
    );
  }

  Widget _buildDepartmentCard(Department dept, Color color) {
    // Рахуємо студентів
    final studentCount = students.where((s) => s.department == dept).length;
    
    final name = dept.toString().split('.').last.toUpperCase();
    final icon = departmentIcons[dept];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.6), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
           BoxShadow(
             color: color.withOpacity(0.3),
             blurRadius: 8,
             offset: const Offset(0, 4),
           )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Students enrolled: $studentCount',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.bottomRight,
            child: Icon(icon, size: 40, color: Colors.white),
          ),
        ],
      ),
    );
  }
}