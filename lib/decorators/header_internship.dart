import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:swe2/models/student.dart';
import '../../../models/internship.dart';

//This defines the caratteristics of the internship page once you hop on it.
//It defines for example its status, pre benefits that are included and some extra info.
class InternshipHeader extends StatefulWidget {
  final Internship internship;

  // Constructor initializes the InternshipHeader widget with a required internship parameter.
  const InternshipHeader({Key? key, required this.internship})
      : super(key: key);

  // This method initializes the state for the `InternshipHeader` widget,
  // linking it to `_InternshipHeaderState`, which manages its mutable state.
  @override
  State<InternshipHeader> createState() => _InternshipHeaderState();
}

// This defines the mutable state for the InternshipHeader widget, allowing
// it to update dynamically when data changes.
class _InternshipHeaderState extends State<InternshipHeader> {
  Student? student; // This nullable variable holds student data
  // fetched asynchronously and is updated within _fetchStudent().

  @override
  void initState() {
    super.initState();
    _fetchStudent(); // Fetch student data regarding that internship
    // when the widget initializes.
  }

  // Formats the date in 'dd/MM/yyyy' format.
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  //fetch all the students that are applicants to that internship using model.
  Future<void> _fetchStudent() async {
    try {
      if (widget.internship.status != "CVcollection" &&
          widget.internship.status != "Interviewing") {
        final fetchedStudent = await Student.getStudentByField(
          'uid',
          widget.internship.employee,
        );
        setState(() {
          student = fetchedStudent;
        });
      }
    } catch (e) {
      print("Error fetching student: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime startDate = widget.internship.startingDate;
    final DateTime endDate = widget.internship.endingDate;
    final List<String> tasks = widget.internship.tasks;
    final terms = widget.internship.terms ?? {};
    final benefits = widget.internship.benefits ?? {};
    // if null (internship with no extra benefit takes an empty map so that
    // in that case will show something on screen.

    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //title
            Center(
              child: Text(
                widget.internship.title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),

            //company and location
            Text(
              key: Key("company_name"),
              "Company: ${widget.internship.companyName}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text("Location: ${widget.internship.location}"),
            const SizedBox(height: 8),

            //task
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: tasks.map((task) {
                return Chip(
                  label: Text(
                    task,
                    style:
                        TextStyle(color: Color(0xFFFFFFFF)), // Dark Teal Text
                  ),
                  backgroundColor: Colors.teal[400],
                );
              }).toList(),
            ),
            const SizedBox(height: 8),

            //start date and end date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  "Start: ${_formatDate(startDate)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  "End: ${_formatDate(endDate)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),

            //description
            const Text(
              "Description:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(widget.internship.description),
            const SizedBox(height: 16),

            //terms
            const Text(
              "Terms:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            //we wrap these rows in a Slidable if you still need that functionality
            Slidable(
              child: Column(
                children: [
                  // --- Row 1 for Terms
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Paid or Not
                      Row(
                        children: [
                          const Icon(Icons.attach_money, color: Colors.green),
                          const SizedBox(width: 4),
                          Text(
                            "Paid: ${terms['isPaid'] == true ? 'Yes' : 'No'}",
                          ),
                        ],
                      ),
                      // If Paid, show Payment Amount
                      if (terms['isPaid'] == true)
                        Row(
                          children: [
                            const SizedBox(width: 8),
                            Text(
                              "Payment: ${terms['paymentAmount'] ?? ''}",
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // --- Row 2 for Terms
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Mentorship
                      Row(
                        children: [
                          const Icon(Icons.school, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            "Mentorship: ${terms['providesMentorship'] == true ? 'Yes' : 'No'}",
                          ),
                        ],
                      ),
                      // Training
                      Row(
                        children: [
                          Icon(Icons.people, color: Colors.blue[200]),
                          const SizedBox(width: 4),
                          Text(
                            "Training: ${terms['providesTraining'] == true ? 'Yes' : 'No'}",
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            ///BENEFITS
            const Text(
              "Benefits:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Column(
              children: [
                // --- Row 1 for Benefits
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Health Insurance
                    Row(
                      children: [
                        const Icon(Icons.health_and_safety, color: Colors.red),
                        const SizedBox(width: 4),
                        Text(
                          "Health: ${benefits['healthInsurance'] == true ? 'Yes' : 'No'}",
                        ),
                      ],
                    ),
                    // Transportation Allowance
                    Row(
                      children: [
                        const Icon(Icons.directions_car, color: Colors.orange),
                        const SizedBox(width: 4),
                        Text(
                          "Transport: ${benefits['transportationAllowance'] == true ? 'Yes' : 'No'}",
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // --- Row 2 for Benefits
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Remote Work
                    Row(
                      children: [
                        const Icon(Icons.computer, color: Colors.black),
                        const SizedBox(width: 4),
                        Text(
                          "Remote: ${benefits['remoteWorkOption'] == true ? 'Yes' : 'No'}",
                        ),
                      ],
                    ),
                    // Gym membership
                    Row(
                      children: [
                        const Icon(Icons.sports_gymnastics,
                            color: Colors.black),
                        const SizedBox(width: 4),
                        Text(
                          "Gym: ${benefits['gymMembership'] == true ? 'Yes' : 'No'}",
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Additional "others"
                if (benefits['others'] != null && benefits['others'].isNotEmpty)
                  ...List<Widget>.from(
                    benefits['others'].map<Widget>(
                      (otherBenefit) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          children: [
                            const Icon(Icons.add, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(child: Text(otherBenefit)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            if (widget.internship.status != "CVcollection" &&
                widget.internship.status != "Interviewing")
              student != null
                  ? Row(
                      children: [
                        const Text(
                          "Student: ",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text("${student!.name} ${student!.surname}")
                      ],
                    )
                  : const SizedBox.shrink(),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

class SliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final bool showBar;

  SliverHeaderDelegate({required this.child, required this.showBar});

  @override
  double get minExtent => showBar ? 60.0 : 0.0;

  @override
  double get maxExtent => showBar ? 100.0 : 10.0;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      elevation: 4,
      child: Container(
        color: Colors.white,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
