import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/internship.dart';

class InternshipHeader extends StatelessWidget {
  final Internship internship;

  const InternshipHeader({Key? key, required this.internship})
      : super(key: key);

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    DateTime startDate = internship.startingDate;
    DateTime endDate = internship.endingDate;
    List<String> tasks = internship.tasks;

    return SizedBox(
      //2/5 of the screen height
      height: MediaQuery.of(context).size.height * 0.4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              internship.title,
              style: TextStyle(fontWeight: FontWeight.bold, height: 2),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 2),
          Text(
            "Company: ${internship.companyName}",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2),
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
          SizedBox(height: 4),
          Text(
            "Start Date: ${_formatDate(startDate)}",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2),
          Text(
            "End Date: ${_formatDate(endDate)}",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            "Description:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2),
          Text(
            internship.description,
            style: TextStyle(),
          ),
          SizedBox(height: 2),
          Text(
            "Terms:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              //is paid
              Row(
                children: [
                  Icon(Icons.attach_money, color: Colors.green),
                  SizedBox(width: 4),
                  Text("Paid: ${internship.terms?['isPaid'] ? 'Yes' : 'No'}"),
                ],
              ),
              if(internship.terms?['isPaid'] == true)
                Text(
                  "Paid: ${internship.terms?['paymentAmount']}",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              //mentorship
              Row(
                children: [
                  Icon(Icons.school, color: Colors.blue),
                  SizedBox(width: 4),
                  Text("Mentorship: ${internship.terms?['providesMentorship']
                      ? 'Yes'
                      : 'No'}"),
                ],
              ),
              //training
              Row(
                children: [
                  Icon(Icons.people, color: Colors.blue[200]),
                  SizedBox(width: 4),
                  Text("Training: ${internship.terms?['providesTraining']
                      ? 'Yes'
                      : 'No'}"),
                ],
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            "Benefits:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      Icon(Icons.health_and_safety, color: Colors.red),
                      SizedBox(width: 4),
                      Text(
                          "Health Insurance: ${internship.benefits?['healthInsurance']
                              ? 'Yes'
                              : 'No'}"),
                    ],
                  ),
                  //transportation
                  Row(
                    children: [
                      Icon(Icons.directions_car, color: Colors.orange),
                      SizedBox(width: 4),
                      Text("Transportation: ${internship
                          .benefits?['transportationAllowance'] ? 'Yes' : 'No'}"),
                    ],
                  ),
                  //remote work
                  Row(
                    children: [
                      Icon(Icons.computer, color: Colors.black),
                      SizedBox(width: 4),
                      Text("Smart working: ${internship
                          .benefits?['remoteWorkOption'] ? 'Yes' : 'No'}"),
                    ],
                  ),
                  //gym membership
                  Row(
                    children: [
                      Icon(Icons.sports_gymnastics, color: Colors.black),
                      SizedBox(width: 4),
                      Text("Gym membership: ${internship
                          .benefits?['gymMembership'] ? 'Yes' : 'No'}"),
                    ],
                  ),
                ],
              ),
              //others
              if (internship.benefits?['others'] != null && internship.benefits?['others'].isNotEmpty)
                ...internship.benefits?['others'].map<Widget>((benefit) {
                  return Row(
                    children: [
                      Icon(Icons.add, color: Colors.grey),
                      SizedBox(width: 4),
                      Text(benefit),
                    ],
                  );
                }).toList(),          ],
          ),
        ],
      ),
    );
  }
}
