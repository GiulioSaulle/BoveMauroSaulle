import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/student.dart';
import '../../models/internship.dart';

class StudentDetailFeedback extends StatefulWidget {
  final Student student;
  final String companyId;
  final Internship internship;

  StudentDetailFeedback({
    Key? key,
    required this.student,
    required this.companyId,
    required this.internship,
  }) : super(key: key);

  @override
  _StudentDetailFeedbackState createState() => _StudentDetailFeedbackState();
}

class _StudentDetailFeedbackState extends State<StudentDetailFeedback> with TickerProviderStateMixin {
  late Future<Student> student;
  late TabController _tabController;

  List<Map<String, dynamic>> thisInternshipFeedbacks = [];
  List<Map<String, dynamic>> previousExperiencesFeedbacks = [];

  @override
  void initState() {
    super.initState();
    _fetchFeedbacks();

    _tabController = TabController(length: 2, vsync: this);
  }
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchFeedbacks() async {
    try {
      QuerySnapshot thisFeedbackSnapshot = await widget.internship.getFeedback(
        widget.student.uid,
        widget.internship.id,
      );

      thisInternshipFeedbacks = thisFeedbackSnapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();

      QuerySnapshot previousFeedbackSnapshot = await widget.internship.getPreviousFeedback(
        widget.student.uid,
      );

      previousExperiencesFeedbacks = previousFeedbackSnapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();

      setState(() {});
    } catch (e) {
      print('Error fetching feedbacks: $e');
    }
  }

  Future<void> _hireStudent() async {
    try {
      widget.internship.hireAppliant(widget.student.uid, widget.internship.title, widget.internship.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student hired successfully!')),
      );
    } catch (e) {
      print('Error hiring student: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error hiring student.')),
      );
    }
  }

  Future<void> _rejectStudent() async {
    try {
      await  widget.internship.rejectApplicant(widget.student.uid, widget.internship.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student rejected successfully!')),
      );
    } catch (e) {
      print('Error rejecting student: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error rejecting student.')),
      );
    }
  }

  Widget _buildFeedbackCards(List<Map<String, dynamic>> feedbacks) {
    return ListView.builder(
      itemCount: feedbacks.length,
      itemBuilder: (context, index) {
        final feedback = feedbacks[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feedback['note'] ?? 'No Feedback Provided',
                  style: const TextStyle(fontSize: 16.0),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    (feedback['timestamp'] as Timestamp?)?.toDate().toString() ??
                        'Unknown Date',
                    style: const TextStyle(fontSize: 12.0, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Feedback Details'),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Student details at the top
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Name: ${widget.student.name} ${widget.student.surname}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'Email: ${widget.student.email}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                Text(
                  'University: ${widget.student.university}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                Text(
                  'Phone: ${widget.student.phone.isNotEmpty ? widget.student.phone : 'Not provided'}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          // Tab bar below the details
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'This Internship'),
              Tab(text: 'Previous Experiences'),
            ],
          ),
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFeedbackCards(thisInternshipFeedbacks),
                _buildFeedbackCards(previousExperiencesFeedbacks),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white, backgroundColor: Colors.green),
              onPressed: _hireStudent,
              child: const Text('Hire'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white, backgroundColor: Colors.red),
              onPressed: _rejectStudent,
              child: const Text('Reject'),
            ),
          ],
        ),
      ),
    );
  }


}
