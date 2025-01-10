import 'package:flutter/material.dart';
import 'package:swe2/decorators/drawers/webpage.dart';
import '../../models/student.dart';
import '../../models/internship.dart';

class StudentDetailPage extends StatefulWidget {
  final String studentName;
  final String? source;
  final String companyId;

  StudentDetailPage({Key? key, required this.studentName, this.source, required this.companyId}) : super(key: key);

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

  Future<void> _showInternshipList(BuildContext context) async {
    List<Internship> internships = await Internship.getByCompany(widget.companyId);

    List<Internship> filteredInternships = internships
        .where((internship) =>
    internship.status == 'CVcollection' || internship.status == 'Interviewing')
        .toList();

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return ListView.builder(
          itemCount: filteredInternships.length,
          itemBuilder: (context, index) {
            final internship = filteredInternships[index];
            return ListTile(
              title: Text(internship.title),
              subtitle: Text(internship.status),
              onTap: () {
                // Handle internship selection logic here
                Navigator.pop(context);
              },
            );
          },
        );
      },
    );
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
                WebpageHyperlink(webpage: student.webpage),
                SizedBox(height: 10),
                //phone, if not provided states it
                Text(
                  'Phone: ${student.phone.isNotEmpty ? student.phone : 'Not provided'}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20),
                Expanded(child: Container()), // Push the button to the bottom
                if (widget.source == 'company_homepage') // Conditionally show the button
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green, // Set the button color to green
                        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _showInternshipList(context),
                      child: Text(
                        'Invite',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
