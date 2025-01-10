import 'package:flutter/material.dart';
import 'package:swe2/screens/details/student_details.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../../decorators/drawers/webpage.dart';
import '../../models/student.dart';
import '../../models/university.dart';
import '../../models/internship.dart';
import '../../decorators/tiles.dart';
import '../../services/utility_functions.dart';
import '../internship/internship_student/internship_status_student.dart';

class UniversityDetailPage extends StatelessWidget {
  final University university;

  UniversityDetailPage({Key? key, required this.university}) : super(key: key);

  //TODO add a fetch from here of the students
  Future<List<Student>> _fetchStudents() async {

    //if no students are associated, return an empty list
    if (university.students.isEmpty) {
      return [];
    }
      //fetch student details for each student UID
      List<Student> students = [];
      for (String studentId in university.students) {
        try {
          Student student = await Student.fetchStudent(studentId);
          students.add(student);
        } catch (e) {
          debugPrint('Error fetching student with ID $studentId: $e');
        }
      }
    return students;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('University Details'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //name
            Text(
              'Name: ${university.name}',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            //location
            Text(
              'Location: ${university.location}',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 10),
            //webpage
            WebpageHyperlink(webpage: university.webpage),
            SizedBox(height: 20),
            //internship list
            Expanded(
              child: FutureBuilder<List<Student>>(
                future: _fetchStudents(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text('No student enrolled.'));
                  }

                  final students = snapshot.data!;
                  return ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return StudentTile(
                        student: student,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StudentDetailPage(
                                studentName: student.name,
                                companyId: '',
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
