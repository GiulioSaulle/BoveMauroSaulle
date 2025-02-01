import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:swe2/decorators/webpage.dart';
import 'package:swe2/models/company.dart';
import 'package:swe2/services/utility_functions.dart';
import '../../models/student.dart';
import '../../models/internship.dart';
import '../../services/notification_services/notification.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import '../../services/web_helper/web_helper_stub.dart'
if (dart.library.html) '../../services/web_helper/web_helper.dart';

//this is the detail page to visualize info about students
class StudentDetailPage extends StatefulWidget {
  final String studentId;
  final String? source; // source can be nullable
  final String companyId;

  const StudentDetailPage(
      {super.key,
      required this.studentId,
      this.source,
      required this.companyId});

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

  //fetch and show the list of internships to invite the selected student.
  //(functionality avaible just for company)
  Future<void> _showInternshipList(BuildContext context) async {
    //internships of the company
    List<Internship> internships =
        await Internship.getByCompany(widget.companyId);
    Company company = await Company.getCompanyByField('uid', widget.companyId);

    //internships of the company filtered by status
    List<Internship> filteredInternships = internships
        .where((internship) =>
            internship.status == 'CVcollection' ||
            internship.status == 'Interviewing')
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
                    NotificationService notificationService =
                        NotificationService();
                    await notificationService.sendNotificationToStudent(
                      studentId: widget.studentId,
                      title: 'Invitation Received',
                      message:
                          'You have been invited to the internship: ${internship.title}',
                      sender: company.name,
                      internshipId: internship.id,
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      //Indicate that the invitation has been sent for the internship
                      SnackBar(
                          content:
                              Text('Invitation sent for ${internship.title}')),
                    );
                    Navigator.pop(context);
                  } catch (e) {
                    //Create a constant text message informing about
                    // the error in sending the invitation
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Failed to send invitation')),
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

  //view pdf
  void _viewPdf() async {
    try {
      //fetch student
      Student? student =
          await Student.getStudentByField('uid', widget.studentId);

      if (student != null) {
        //get CV
        final String? cvUrl = student.cv['curriculum'];
        if (cvUrl != null && cvUrl.isNotEmpty) {
          // go to pdf view screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PdfViewerScreen(
                pdfUrl: cvUrl,
              ),
            ),
          );
        } else {
          throw Exception("No CV available for this student.");
        }
      } else {
        throw Exception("Student not found.");
      }
    } catch (e) {
      print("Error fetching CV URL: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading CV: $e")),
      );
    }
  }

  //build the cv fields lists to show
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
          //define cv for simplicity
          final cv = student.cv;

          //tab controller to show the tabs of the CV info
          return DefaultTabController(
            length: 3,
            child: NestedScrollView(
              headerSliverBuilder:
                  (BuildContext context, bool innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //name and surname
                          Text(
                            'Name: ${student.name} ${student.surname}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Email
                          Text(
                            'Email: ${student.email}',
                            key: Key('student_email_text'),
                            style: const TextStyle(fontSize: 16),
                          ),

                          const SizedBox(height: 10),
                          //university
                          Text('University: ${student.university}',
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 10),
                          //webpage
                          WebpageHyperlink(webpage: student.webpage),
                          const SizedBox(height: 10),
                          //phone
                          Text(
                            'Phone: ${student.phone.isNotEmpty ? student.phone : 'Not provided'}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 20),
                          //View CV button
                          Center(
                            child: ElevatedButton(
                              onPressed: () {
                                if (cv['curriculum'] != null &&
                                    cv['curriculum'].isNotEmpty &&
                                    cv['curriculum'] != " ") {
                                  _viewPdf();
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'No CV available for this student.')),
                                  );
                                }
                              },
                              child: const Text(
                                'View CV',
                                style: TextStyle(
                                    fontSize: 18, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  //tabs head
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SliverTabBarDelegate(
                      const TabBar(
                        tabs: [
                          Tab(text: "Experience"),
                          Tab(text: "Skills"),
                          Tab(text: "Attitudes"),
                        ],
                      ),
                    ),
                  ),
                ];
              },
              //tabs content
              body: TabBarView(
                children: [
                  //experience
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildCvField('Experience', cv['experience']),
                  ),
                  //skills
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCvField('Skills', cv['skills']),
                      ],
                    ),
                  ),
                  //attitudes
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCvField('Attitudes', cv['attitudes']),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      //if it's the company making the request, then show button
      //to invite to internship
      bottomNavigationBar: FutureBuilder<bool>(
        future: isCompany,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          }
          if (snapshot.hasData && snapshot.data == true) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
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
    );
  }
}

//tab bar delegate
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}

//page for view the pdf
class PdfViewerScreen extends StatefulWidget {
  final String pdfUrl;

  const PdfViewerScreen(
      {super.key, required this.pdfUrl});

  @override
  _PdfViewerScreenState createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? localPath;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _downloadPdf();
  }

  //download the PDF file
  Future<void> _downloadPdf() async {
    try {
      if (kIsWeb) {
        //Web
        WebHelper.openPdf(widget.pdfUrl);
        //close THIS page after download
        //NOT the pdf one
        Navigator.pop(context);
        return;
      }

      //Mobile
      final tempDir = await getTemporaryDirectory();
      final tempFile = File("${tempDir.path}/student_cv.pdf");
      print("downloading PDF...");
      final ref = FirebaseStorage.instance.refFromURL(widget.pdfUrl);
      final downloadTask = ref.writeToFile(tempFile);
      await downloadTask;

      print("PDF downloaded successfully: ${tempFile.path}");

      //update new PDF path
      setState(() {
        localPath = tempFile.path;
        isLoading = false;
      });
    } catch (e) {
      print("error downloading PDF: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("error downloading PDF: $e")),
      );
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CV Viewer'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator())
          : localPath != null
              ? PDFView(
                  filePath: localPath!,
                  enableSwipe: true,
                  swipeHorizontal: false,
                  autoSpacing: true,
                  pageFling: true,
                  onError: (error) {
                    print("PDF view error: $error");
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("PDF view error: $error")),
                    );
                  },
                  onRender: (_pages) {
                    print("rendered PDF with $_pages pages.");
                  },
                  onPageChanged: (page, total) {
                    print("page changed: $page of $total");
                  },
                )
              : const Center(child: Text("No PDF available.")),
    );
  }
}
