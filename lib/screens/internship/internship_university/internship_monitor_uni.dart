import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:intl/intl.dart';
import '../../../decorators/card.dart';
import '../../../models/feedback.dart';
import '../../../models/internship.dart';
import '../../../models/student.dart';

//this permits the university to see the status of the internship
//and also its applicants, his feedback (ALL feedback MUST be visible to university)
//also the university can STOP the internship, adjusting his status to Terminated
class universityInternshipMonitor extends StatefulWidget {
  final Internship internship;

  universityInternshipMonitor({required this.internship});

  @override
  _universityInternshipMonitorState createState() =>
      _universityInternshipMonitorState();
}

class _universityInternshipMonitorState
    extends State<universityInternshipMonitor> {
  List<Map<String, String>> _applicants = [];
  String _currentStatus = 'CVcollection';
  final PageController _pageController = PageController(viewportFraction: 0.8);
  List<StudentFeedbackModel> studentFeedback = [];
  List<CompanyFeedbackModel> companyFeedback = [];
  final List<String> _statuses = [
    'CVcollection',
    'Interviewing',
    'Ongoing',
    'Completed',
    'Terminated',
    'Archived'
  ];

  @override
  void initState() {
    super.initState();
    //fetch applicants of the internship
    _fetchApplicants();
    //assign current status of the internship
    _currentStatus = widget.internship.status;
    //load feedback if it is in right state
    if (!(_currentStatus == "CVcollection" || _currentStatus == "Interviewing")){
      _loadFeedbackData();
    }
    print("studentFeedback");
    print(studentFeedback);
  }

  //fetch applicants from db
  Future<void> _fetchApplicants() async {
    _applicants = await Internship.fetchApplicants(widget.internship.id);
  }

  //get values for progress bar based of the index of the status
  double _getProgressValue() {
    int currentIndex = _statuses.indexOf(_currentStatus);
    return currentIndex / (_statuses.length - 1);
  }

  //load the feedback of the ongoing internship
  //append the feedback of the company and student
  Future<void> _loadFeedbackData() async {
    try {
      print(widget.internship.status);
      final fetchedStudentFeedback =
      await StudentFeedbackModel.fetchFeedbackForStudent(widget.internship.employee);
      final fetchedCompanyFeedback =
      await CompanyFeedbackModel.fetchFeedbackForCompany(widget.internship.id);

      //update the state
      setState(() {
        studentFeedback = fetchedStudentFeedback;
        companyFeedback = fetchedCompanyFeedback;
      });;
        print(studentFeedback);
    } catch (e) {
      print('Error loading feedback: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    DateTime startDate = widget.internship.startingDate;
    DateTime endDate = widget.internship.endingDate;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("Internship Details"),
        leading: BackButton(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              //title
              child: Text(
                widget.internship.title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16),
            //Start date
            Text(
              "Start Date: ${DateFormat('dd/MM/yyyy').format(startDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            //end date
            Text(
              "End Date: ${DateFormat('dd/MM/yyyy').format(endDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            //description
            Text(
              "Description:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(widget.internship.description),
            SizedBox(height: 16),
            //applicants
            Text(
              "Applicants:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            //check on the applicants presence
            //if there are none print a message
            _currentStatus == "CVcollection" || _currentStatus == "Interviewing"
                ? _applicants.isEmpty
                    ? Text("No applicants yet.")
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: _applicants.length,
                        itemBuilder: (context, index) {
                          final applicant = _applicants[index];
                          return ListTile(
                            title: Text(
                                "${applicant['name']} ${applicant['surname']}"),
                          );
                        },
                      )
                :
                //show internship feedbacks
                DefaultTabController(
                    length: 2,
                    child: Expanded(
                      child: Column(
                        children: [
                          TabBar(
                            tabs: [
                              Tab(text: "Student Feedback"),
                              Tab(text: "Company Feedback"),
                            ],
                          ),
                          Expanded(
                            child: TabBarView(
                              children: [
                                studentFeedback.isEmpty
                                    ? Center(
                                        child: Text(
                                            "No student feedback available"))
                                    : ListView.builder(
                                        itemCount: studentFeedback.length,
                                        itemBuilder: (context, index) {
                                          return buildStudentFeedbackCard(
                                            feedback: studentFeedback[index],
                                            studentFeedback: studentFeedback,
                                          );
                                        },
                                      ),
                                companyFeedback.isEmpty
                                    ? Center(
                                        child: Text(
                                            "No company feedback available"))
                                    : ListView.builder(
                                        itemCount: companyFeedback.length,
                                        itemBuilder: (context, index) {
                                          return buildCompanyFeedbackCard(
                                            feedback: companyFeedback[index],
                                            companyFeedback: companyFeedback,
                                          );
                                        },
                                      ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
      //bottom bar stating progresses of the application
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: LinearPercentIndicator(
          lineHeight: 30.0,
          percent: _getProgressValue(),
          backgroundColor: Colors.grey.shade300,
          linearGradient: const LinearGradient(
            colors: [
              Colors.redAccent,
              Colors.yellow,
              Colors.green,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
          barRadius: const Radius.circular(10),
          center: Text(
            _currentStatus,
            style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: Colors.black),
          ),
          animation: true,
          animationDuration: 1500,
        ),
      ),
    );
  }
}
