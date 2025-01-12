import 'package:flutter/material.dart';
import 'package:swe2/decorators/webpage.dart';
import 'package:swe2/services/utility_functions.dart';
import '../../models/student.dart';
import '../../models/internship.dart';
import '../../services/notification_services/notification.dart';

//this is the detail page to visualize info about students
class StudentDetailPage extends StatefulWidget {
  final String studentId;
  final String? source;
  final String companyId;

  StudentDetailPage({Key? key, required this.studentId, this.source, required this.companyId}) : super(key: key);

  @override
  _StudentDetailPageState createState() => _StudentDetailPageState();
}

class _StudentDetailPageState extends State<StudentDetailPage> {
  late Future<Student> student;
  late Future<bool> isCompany;

  @override
  void initState() {
    super.initState();
    //fetch the student by id
    student = Student.getStudentByField('uid', widget.studentId);
    //check if current user is company
    isCompany = currentUserIsCompany();
  }

  //fetch and show the list of internships to invite the student
  Future<void> _showInternshipList(BuildContext context) async {
    //internships of the company
    List<Internship> internships = await Internship.getByCompany(widget.companyId);

    //internships of the company filtered by status
    List<Internship> filteredInternships = internships
        .where((internship) =>
    internship.status == 'CVcollection' || internship.status == 'Interviewing')
        .toList();

    //list building by modal bottom sheet (can be changed)

    showModalBottomSheet(
      context: context,
          isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          //add horizontal padding
          padding: EdgeInsets.symmetric(horizontal: 1.0),
          //sets height
          height: MediaQuery.of(context).size.height * 0.7,
          child: ListView.builder(
            itemCount: filteredInternships.length,
            itemBuilder: (context, index) {
              final internship = filteredInternships[index];
              return ListTile(
                title: Text(internship.title),
                subtitle: Text(internship.status),
                onTap: () async {
                  try {
                    //send invitation using notification service
                    NotificationService notificationService = NotificationService();
                    await notificationService.sendInvitation(
                      studentId: widget.studentId,
                      internshipId: internship.id,
                      internshipTitle: internship.title,
                      companyId: widget.companyId,
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Invitation sent for ${internship.title}')),
                    );
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to send invitation')),
                    );
                  }
                },
              );
            },
          ),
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
      //fetch student, handle errors in case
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
                //name
                Text(
                  'Name: ${student.name} ${student.surname}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                //surname
                Text(
                  'Email: ${student.email}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 10),
                //university
                Text(
                  'University: ${student.university}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 10),
                //webpage link
                WebpageHyperlink(webpage: student.webpage),
                SizedBox(height: 10),
                //phone, if not provided states it
                Text(
                  'Phone: ${student.phone.isNotEmpty ? student.phone : 'Not provided'}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20),
                //button to the bottom
                Expanded(child: Container()),
                //if it's the company making the request, then show this
                FutureBuilder<bool>(
                  future: isCompany,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SizedBox.shrink(); // Show nothing while checking
                    }
                    if (snapshot.hasData && snapshot.data == true) {
                      return Align(
                        alignment: Alignment.bottomCenter,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => _showInternshipList(context),
                          child: Text(
                            'Invite to Internship',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      );
                    }
                    //hide button if not a company
                    return SizedBox.shrink();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
