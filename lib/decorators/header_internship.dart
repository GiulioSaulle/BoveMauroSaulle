import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/internship.dart';

class InternshipHeader extends StatelessWidget {
  final Internship internship;

  const InternshipHeader({Key? key, required this.internship}) : super(key: key);

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    DateTime startDate = internship.startingDate;
    DateTime endDate = internship.endingDate;
    List<String> tasks = internship.tasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            internship.title,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: 16),
        Text(
          "Company: ${internship.companyName}",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: tasks.map((task) {
            return Chip(
              label: Text(task),
              backgroundColor: Colors.blue.shade100,
            );
          }).toList(),
        ),
        SizedBox(height: 16),
        Text(
          "Start Date: ${_formatDate(startDate)}",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          "End Date: ${_formatDate(endDate)}",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        Text(
          "Description:",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          internship.description,
          style: TextStyle(fontSize: 16),
        ),
      ],
    );
  }
}
