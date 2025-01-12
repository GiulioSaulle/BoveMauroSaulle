import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:intl/intl.dart';
import '../../../models/internship.dart';

//this permits the university to see the status of the internship
class universityInternshipMonitor extends StatefulWidget {
  final Internship internship;

  universityInternshipMonitor({required this.internship});

  @override
  _universityInternshipMonitorState createState() => _universityInternshipMonitorState();
}

class _universityInternshipMonitorState extends State<universityInternshipMonitor> {
  List<Map<String, String>> _applicants = [];
  String _currentStatus = 'CVcollection';
  final List<String> _statuses = [
    'CVcollection',
    'Applied',
    'Interviewing',
    'Accepted',
    'Ongoing',
    'Completed',
    'Terminated',
    'Archived'
  ];

  @override
  void initState() {
    super.initState();
    _fetchApplicants();
    _currentStatus = widget.internship.status;
  }

  //fetch applicants from db
  Future<void> _fetchApplicants() async {
    _applicants = await Internship.fetchApplicants(widget.internship.id);
  }

  double _getProgressValue() {
    int currentIndex = _statuses.indexOf(_currentStatus);
    return currentIndex / (_statuses.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    DateTime cvDeadline = widget.internship.cvCollectionDeadline;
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
              child: Text(
                widget.internship.title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16),
            Text(
              "Start Date: ${DateFormat('dd/MM/yyyy').format(startDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "End Date: ${DateFormat('dd/MM/yyyy').format(endDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              "Description:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(widget.internship.description),
            SizedBox(height: 16),
            Text(
              "Applicants:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            _applicants.isEmpty
                ? Text("No applicants yet.")
                : ListView.builder(
              shrinkWrap: true,
              itemCount: _applicants.length,
              itemBuilder: (context, index) {
                final applicant = _applicants[index];
                return ListTile(
                  title: Text("${applicant['name']} ${applicant['surname']}"),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: LinearPercentIndicator(
          lineHeight: 30.0,
          percent: _getProgressValue(),
          backgroundColor: Colors.grey.shade300,
          linearGradient: LinearGradient(
            colors: [
              Colors.redAccent,
              Colors.yellow,
              Colors.green,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
          barRadius: Radius.circular(10),
          center: Text(
            _currentStatus,
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          animation: true,
          animationDuration: 1500,
        ),
      ),
    );
  }
}
