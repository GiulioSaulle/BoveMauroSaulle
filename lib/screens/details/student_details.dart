import 'dart:convert';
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

  const StudentDetailPage({super.key, required this.studentId, this.source, required this.companyId});

  @override
  _StudentDetailPageState createState() => _StudentDetailPageState();
}

class _StudentDetailPageState extends State<StudentDetailPage> {
  late Future<Student> student;
  late Future<bool> isCompany;
  late Future<bool> isUniversity;
  late Future<bool> isValid;

  @override
  void initState() {
    super.initState();
    //fetch the student by id
    student = Student.getStudentByField('uid', widget.studentId);
    //check if current user is company
    isCompany = currentUserIsCompany();
    isUniversity = currentUserIsUniversity();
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
          padding: const EdgeInsets.symmetric(horizontal: 1.0),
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
                      //Indicate that the invitation has been sent for the internship
                      SnackBar(content: Text('Invitation sent for ${internship.title}')),
                    );
                    Navigator.pop(context);
                  } catch (e) {
                    //Create a constant text message informing about
                    // the error in sending the invitation
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to send invitation')),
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


  void _viewPdf(String base64Pdf) {
    final pdfBytes = base64Decode(base64Pdf);
    //TODO implement PDF viewer logic using a package like `flutter_pdfview`.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfViewerScreen(pdfBytes: pdfBytes),
      ),
    );
  }

  Widget _buildCvField(String title, dynamic content) {
    if (content == null || content.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        if (content is List || content is Set)
          ...content.map((item) => Text('- $item')).toList()
        else if (content is String)
          Text(content),
        const SizedBox(height: 15),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Details'),
        centerTitle: true,
      ),
      //fetch student, handle errors in case
      body: FutureBuilder<Student>(
        future: student,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Student not found.'));
          }

          //student data snapshot
          final student = snapshot.data!;
          //define cv for semplicity
          final cv = student.cv;


          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //name
                Text(
                  'Name: ${student.name} ${student.surname}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                //surname
                Text(
                  'Email: ${student.email}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                //university
                Text(
                  'University: ${student.university}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                //webpage link
                WebpageHyperlink(webpage: student.webpage),
                const SizedBox(height: 10),
                //phone, if not provided states it
                Text(
                  'Phone: ${student.phone.isNotEmpty ? student.phone : 'Not provided'}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                //print CV information of the student if the user is company or university
                FutureBuilder<bool>(
                          future: isCompany,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const SizedBox.shrink();
                            }
                            if (snapshot.hasData && snapshot.data == true) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildCvField('Experience', cv['experience']),
                                  _buildCvField('Skills', cv['skills']),
                                  _buildCvField('Attitudes', cv['attitudes']),
                                  const SizedBox(height: 20),
                                  Center(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        if (cv['curriculum'] != null && cv['curriculum'].isNotEmpty && cv['curriculum']!=" ") {
                                          _viewPdf(cv['curriculum']);
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('No CV available for this student.')),
                                          );
                                        }
                                      },
                                      child: const Text('View CV',
                                        style: TextStyle(fontSize: 18, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                //button to the bottom
                Expanded(child: Container()),
                //if it's the company making the request, then show button
                //to invite to internship
                FutureBuilder<bool>(
                  future: isCompany,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox.shrink();
                    }
                    if (snapshot.hasData && snapshot.data == true) {
                      return Align(
                        alignment: Alignment.bottomCenter,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => _showInternshipList(context),
                          child: const Text(
                            'Invite to Internship',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      );
                    }
                    //hide button if not a company
                    return const SizedBox.shrink();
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

//this is the page for viewing files
class PdfViewerScreen extends StatelessWidget {
  final pdfBytes;

  const PdfViewerScreen({super.key, required this.pdfBytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Viewer'),
        centerTitle: true,
      ),
      body: const Center(
        //use a package like flutter_pdfview to render the PDF.
        child: Text('PDF Viewer implementation goes here.'),
      ),
    );
  }
}
