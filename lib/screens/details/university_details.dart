import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:swe2/screens/details/student_details.dart';
import '../../decorators/webpage.dart';
import '../../models/student.dart';
import '../../models/university.dart';
import '../../decorators/tiles.dart';
import '../../services/firestore_service.dart';

//details for university
class UniversityDetailPage extends StatelessWidget {
  final University university;

  const UniversityDetailPage({super.key, required this.university});

  //fetch students from db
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
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('University Details'),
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
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            //location
            Text(
              'Location: ${university.location}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            //webpage
            WebpageHyperlink(webpage: university.webpage),
            const SizedBox(height: 20),
            //internship list of student enrolled,
            //Each student is represented by a clickable
            // tile that navigates to the student's detail page.
            Expanded(
              child: FutureBuilder<List<Student>>(
                future: _fetchStudents(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No student enrolled.'));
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
                                studentId: student.uid,
                                companyId: currentUser?.uid ?? "",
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
