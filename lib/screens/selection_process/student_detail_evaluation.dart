import 'package:flutter/material.dart';
import '../../decorators/card.dart';
import '../../models/interview_evaluation.dart';
import '../../models/student.dart';
import '../../models/internship.dart';
import '../../services/matching_algorithm_statistical.dart';

//this gives a page where the company can see the evaluations that the student had
//received for this page and from the previous interviews that has been done
class StudentDetailEvaluation extends StatefulWidget {
  final Student student;
  final String companyId;
  final Internship internship;

  const StudentDetailEvaluation({
    super.key,
    required this.student,
    required this.companyId,
    required this.internship,
  });

  @override
  _StudentDetailEvaluationState createState() => _StudentDetailEvaluationState();
}

class _StudentDetailEvaluationState extends State<StudentDetailEvaluation> with TickerProviderStateMixin {
  late Future<Student> student;
  late TabController _tabController;
  //local Lists of evaluations updated via model
  List<InterviewEvaluation> thisInternshipEvaluations = [];
  List<InterviewEvaluation> previousExperiencesEvaluations = [];

  //initialize tab controller and fetches data
  @override
  void initState() {
    super.initState();
    _fetchEvaluations();
    _tabController = TabController(length: 2, vsync: this);
  }

  //dispose local mem
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  //fetch evaluations from db
  Future<void> _fetchEvaluations() async {
    try {
      //retrieve evaluations for the current internship
      thisInternshipEvaluations = await InterviewEvaluation.getEvaluations(
        widget.student.uid,
        widget.internship.id,
      );

      //retrieve evaluations for previous experiences
      previousExperiencesEvaluations = await InterviewEvaluation.getPreviousEvaluations(
        widget.student.uid,
      );

      setState(() {});
    } catch (e) {
      print('Error fetching evaluations: $e');
    }
  }

  //these methods are to add or eliminate the students from internship collection
  //call hire method
  Future<void> _hireStudent() async {
    try {
      //hire the student by adding to employee field and update the status
      widget.internship.hireApplicant(widget.student.uid, widget.internship.title, widget.internship.id);

      //add interaction hired
      await addInteraction(
          studentId: widget.student.uid,
          internshipId: widget.internship.id,
          action: 'hired');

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

  //call reject method
  Future<void> _rejectStudent() async {
    try {
      //reject the student and cancel his application from the db
      await  widget.internship.rejectApplicant(widget.student.uid, widget.internship.id);

      //add interaction rejected
      await addInteraction(
          studentId: widget.student.uid,
          internshipId: widget.internship.id,
          action: 'rejected');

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

  //build the page
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student details'),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //student details
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //name
                Text(
                  'Name: ${widget.student.name} ${widget.student.surname}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                //email
                Text(
                  'Email: ${widget.student.email}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                //university
                Text(
                  'University: ${widget.student.university}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                //phone
                Text(
                  'Phone: ${widget.student.phone.isNotEmpty ? widget.student.phone : 'Not provided'}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          //tab bar
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'This Internship'),
              Tab(text: 'Previous Experiences'),
            ],
          ),
          //call build card method from card page
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                buildEvaluationCards(thisInternshipEvaluations),
                buildEvaluationCards(previousExperiencesEvaluations),
              ],
            ),
          ),
        ],
      ),
      //buttons to hire or reject student
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            //hire
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white, backgroundColor: Colors.green),
              onPressed: _hireStudent,
              child: const Text('Hire'),
            ),
            //reject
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
