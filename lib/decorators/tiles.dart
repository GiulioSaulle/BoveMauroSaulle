import 'package:flutter/material.dart';
import '../../models/internship.dart';
import '../../models/student.dart';
import '../../models/university.dart';
import '../models/company.dart';
import '../screens/selection_process/interview_company.dart';
import '../screens/selection_process/student_detail_evaluation.dart';
import '../services/utility_functions.dart';

class InternshipTile extends StatelessWidget {
  final Internship internship;
  final VoidCallback onTap;

  const InternshipTile({super.key, required this.internship, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              blurRadius: 5,
              spreadRadius: 2,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.all(16.0),
              leading: const Icon(Icons.work, size: 40.0),
              title: Text(
                internship.title,
                key: Key('company_name_text'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Company: ${internship.companyName}'),
                  Text(internship.description),
                  const SizedBox(height: 8),
                  Text('Start: ${formatDate(internship.startingDate)}'),
                  Text('End: ${formatDate(internship.endingDate)}'),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Row(
                children: [
                  Text(
                  internship.status,
                    key: Key("status_check"),
                    style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                  const SizedBox(width: 5),
                  CircleAvatar(
                    radius: 5,
                    backgroundColor: _getStatusColor(internship.status),
                  ),
                  const SizedBox(width: 25),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Color _getStatusColor(String status) {
    switch (status) {
      case 'CVcollection':
        return Colors.green;
      case 'Applied':
        return Colors.blue;
      case 'Interviewing':
        return Colors.orange;
      case 'Ongoing':
        return Colors.teal;
      case 'Completed':
        return Colors.grey;
      case 'Terminated':
        return Colors.red;
      case 'Archived':
        return Colors.brown;
      default:
        return Colors.black;
    }
  }
}

class StudentTile extends StatelessWidget {
  final Student student;
  final VoidCallback onTap;

  const StudentTile({super.key, required this.student, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: const [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 5,
              spreadRadius: 2,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          leading: const Icon(Icons.person, size: 40.0),
          title: Text(
            "${student.name} ${student.surname}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('Email: ${student.email}'),
          trailing: const Icon(Icons.arrow_forward_ios),
        ),
      ),
    );
  }
}

class ApplicantTile extends StatelessWidget {
  final Student student;
  final VoidCallback onReview;
  final VoidCallback onReject;

  const ApplicantTile({
    super.key,
    required this.student,
    required this.onReview,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: const [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 5,
            spreadRadius: 2,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16.0),
        leading: const Icon(Icons.person, size: 40.0),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${student.name} ${student.surname}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Email: ${student.email}",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),

        subtitle: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.blue,
              ),
              child: const Text("Review"),
              onPressed: onReview,
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.red,
              ),
              child: const Text("Reject"),
              onPressed: onReject,
            ),
          ],
        ),
      ),
    );
  }
}

class InterviewedTile extends StatelessWidget {
  final Student student;
  final Internship internship;
  final VoidCallback onReview;
  final VoidCallback onInterview;

  const InterviewedTile({
    super.key,
    required this.student,
    required this.internship,
    required this.onReview,
    required this.onInterview,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: const [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 5,
            spreadRadius: 2,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16.0),
        leading: const Icon(Icons.person, size: 40.0),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${student.name} ${student.surname}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Email: ${student.email}",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),

        subtitle: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              key: const Key('reviewButton'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.green,
              ),
              child: const Text("Review"),
              onPressed: onReview,
            ),
            const SizedBox(width: 8),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.blue, // Text color
              ),
              child: const Text("Interview"),
              onPressed: onInterview,
            ),
          ],
        ),
      ),
    );
  }
}


class UniversityTile extends StatelessWidget {
  final University university;
  final VoidCallback onTap;

  const UniversityTile({super.key, required this.university, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: const [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 5,
              spreadRadius: 2,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          leading: const Icon(Icons.school, size: 40.0),
          title: Text(
            university.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Webpage: ${university.webpage}'),
              Text('Location: ${university.location}'),
            ],
          ),
          trailing: const Icon(Icons.arrow_forward_ios),
        ),
      ),
    );
  }
}

//company tile with details on it
class CompanyTile extends StatelessWidget {
  final Company company;
  final VoidCallback onTap;

  const CompanyTile({super.key, required this.company, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 5,
              spreadRadius: 2,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          leading: const Icon(Icons.business, size: 40.0),
          title: Text(
            company.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Webpage: ${company.webpage}'),
              Text('Location: ${company.location}'),
            ],
          ),
          trailing: const Icon(Icons.arrow_forward_ios),
        ),
      ),
    );
  }
}

