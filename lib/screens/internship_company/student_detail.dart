import 'package:flutter/material.dart';
import '../../models/student.dart';

class StudentDetailPage extends StatefulWidget {
  final String studentName;

  StudentDetailPage({Key? key, required this.studentName}) : super(key: key);

  @override
  _StudentDetailPageState createState() => _StudentDetailPageState();
}

class _StudentDetailPageState extends State<StudentDetailPage> {
  late Future<Student> student;

  @override
  void initState() {
    super.initState();
    // Fetch the student by name asynchronously
    student = Student.getStudentByField('name', widget.studentName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Student Details'),
        centerTitle: true,
      ),
      body: FutureBuilder<Student>(
        future: student,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return Center(child: Text('Student not found.'));
          }

          final student = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Name: ${student.name} ${student.surname}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  'Email: ${student.email}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 10),
                Text(
                  'University: ${student.university}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 10),
                Text(
                  'Phone: ${student.phone.isNotEmpty ? student.phone : 'Not provided'}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 10),
                Text(
                  'Skills:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                student.cv['skills'] != null && (student.cv['skills']).isNotEmpty
                    ? Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: (student.cv['skills'])
                      .map((skill) => Chip(label: Text(skill)))
                      .toList(),
                )
                    : Text(
                  'No skills listed',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                SizedBox(height: 20),
                Text(
                  'Bio:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  student.bio.isNotEmpty ? student.bio : 'No bio provided',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
