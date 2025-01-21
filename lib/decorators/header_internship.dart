import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/internship.dart';
import 'package:flutter_slidable/flutter_slidable.dart';


class InternshipHeader extends StatelessWidget {
  final Internship internship;

  const InternshipHeader({super.key, required this.internship});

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
              style: const TextStyle(fontWeight: FontWeight.bold, height: 2),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "Company: ${internship.companyName}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            "Location: ${internship.location}",
          ),
          const SizedBox(height: 2),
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
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                "Start Date: ${_formatDate(startDate)}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "End Date: ${_formatDate(endDate)}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            "Description:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            internship.description,
            style: const TextStyle(),
          ),
          const SizedBox(height: 2),
          const Text(
            "Terms:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Column(
            children: [
              Slidable(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    //is paid
                    Row(
                      children: [
                        const Icon(Icons.attach_money, color: Colors.green),
                        const SizedBox(width: 4),
                        Text("Paid: ${internship.terms?['isPaid'] ? 'Yes' : 'No'}"),
                      ],
                    ),
                    if(internship.terms?['isPaid'] == true)
                      Text(
                        "Paid: ${internship.terms?['paymentAmount']}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    //mentorship
                    Row(
                      children: [
                        const Icon(Icons.school, color: Colors.blue),
                        const SizedBox(width: 4),
                        Text("Mentorship: ${internship.terms?['providesMentorship']
                            ? 'Yes'
                            : 'No'}"),
                      ],
                    ),
                    //training
                    Row(
                      children: [
                        Icon(Icons.people, color: Colors.blue[200]),
                        const SizedBox(width: 4),
                        Text("Training: ${internship.terms?['providesTraining']
                            ? 'Yes'
                            : 'No'}"),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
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
                      const Icon(Icons.health_and_safety, color: Colors.red),
                      const SizedBox(width: 4),
                      Text(
                          "Health Insurance: ${internship.benefits?['healthInsurance']
                              ? 'Yes'
                              : 'No'}"),
                    ],
                  ),
                  //transportation
                  Row(
                    children: [
                      const Icon(Icons.directions_car, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text("Transportation: ${internship
                          .benefits?['transportationAllowance'] ? 'Yes' : 'No'}"),
                    ],
                  ),
                  //remote work
                  Row(
                    children: [
                      const Icon(Icons.computer, color: Colors.black),
                      const SizedBox(width: 4),
                      Text("Smart working: ${internship
                          .benefits?['remoteWorkOption'] ? 'Yes' : 'No'}"),
                    ],
                  ),
                  //gym membership
                  Row(
                    children: [
                      const Icon(Icons.sports_gymnastics, color: Colors.black),
                      const SizedBox(width: 4),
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
                      const Icon(Icons.add, color: Colors.grey),
                      const SizedBox(width: 4),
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
