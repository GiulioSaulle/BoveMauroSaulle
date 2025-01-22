import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../decorators/card.dart';
import '../../../decorators/header_internship.dart';
import '../../../models/feedback.dart';
import '../../../models/internship.dart';
import '../../feedback/feedback_company.dart';

//this page is for the internship to fetch the feedback from the company
class InternshipCompanyDetailPage extends StatefulWidget {
  final Internship internship;
  final String companyId;

  const InternshipCompanyDetailPage(
      {super.key, required this.internship, required this.companyId});

  @override
  _InternshipCompanyDetailPageState createState() =>
      _InternshipCompanyDetailPageState();
}

class _InternshipCompanyDetailPageState
    extends State<InternshipCompanyDetailPage> {
  List<StudentFeedbackModel> studentFeedback = [];
  List<CompanyFeedbackModel> companyFeedback = [];

  @override
  void initState() {
    super.initState();
    _loadFeedbackData();
  }

  //load feedback data for the internship
  Future<void> _loadFeedbackData() async {
    try {
      //if internship ended, the company can see the feedbacks given by student
      if (widget.internship.status == "Terminated" || widget.internship.status == "Archived") {
        final studentFeedbackData = await StudentFeedbackModel
            .fetchFeedbackForStudent(
            widget.internship.id);
        setState(() {
          studentFeedback = studentFeedbackData;
        });
      }
        final companyFeedbackData = await CompanyFeedbackModel.fetchFeedbackForCompany(
            widget.internship.id);
      print(companyFeedbackData);
        setState(() {
            companyFeedback = companyFeedbackData;
        });
    } catch (e) {
      print('Error loading feedback: $e');
    }
  }

  // Format the date
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    DateTime startDate = widget.internship.startingDate;
    DateTime endDate = widget.internship.endingDate;
    List<String> tasks = widget.internship.tasks;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Internship Details"),
        leading: const BackButton(),
      ),
      body:
      Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InternshipHeader(internship: widget.internship),
                const SizedBox(height: 4),
                DefaultTabController(
                  length: 2,
                  child: Expanded(
                    child: Column(
                      children: [
                        const TabBar(
                          tabs: [
                            Tab(text: "Student Feedback"),
                            Tab(text: "Company Feedback"),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              studentFeedback.isEmpty
                                  ? const Center(
                                      child:
                                          Text("No student feedback available"))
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
                                  ? const Center(
                                      child:
                                          Text("No company feedback available"))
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
        ),
      ),


      bottomNavigationBar: widget.internship.status != "Archived"
          ? Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FeedbackCompany(
                        internshipId: widget.internship.id,
                        companyId: widget.companyId,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text(
                  "Give Feedback",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            )
          : null,
    );
  }
}
