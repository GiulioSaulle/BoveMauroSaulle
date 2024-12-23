import 'package:flutter/material.dart';
import '../../models/internship.dart';
import '../../models/student.dart';
import '../../models/university.dart';

class InternshipTile extends StatelessWidget {
  final Internship internship;
  final VoidCallback onTap;

  const InternshipTile({Key? key, required this.internship, required this.onTap}) : super(key: key);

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
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(internship.description),
                  const SizedBox(height: 8),
                  Text('Start: ${_formatDate(internship.startingDate)}'),
                  Text('End: ${_formatDate(internship.endingDate)}'),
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
                  style: TextStyle(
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

  String _formatDate(DateTime date) {
    String month = date.month.toString().padLeft(2, '0');
    String year = date.year.toString();
    return '$month/$year';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'CVcollection':
        return Colors.orange;
      case 'Applied':
        return Colors.blue;
      case 'Interviewing':
        return Colors.orange;
      case 'Accepted':
        return Colors.purple;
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

  const StudentTile({Key? key, required this.student, required this.onTap}) : super(key: key);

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
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          leading: const Icon(Icons.person, size: 40.0),
          title: Text(
            student.name + " " + student.surname,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('Email: ${student.email}'),
          trailing: const Icon(Icons.arrow_forward_ios),
        ),
      ),
    );
  }
}

class UniversityTile extends StatelessWidget {
  final University university;
  final VoidCallback onTap;

  const UniversityTile({Key? key, required this.university, required this.onTap}) : super(key: key);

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


