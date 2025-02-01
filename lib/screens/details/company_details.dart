import 'package:flutter/material.dart';
import 'package:swe2/decorators/webpage.dart';
import '../../decorators/tiles.dart';
import '../../models/company.dart';
import '../../models/internship.dart';
import '../../services/utility_functions.dart';
import '../internship/internship_student/internship_status_student.dart';
import '../internship/internship_university/internship_monitor_uni.dart';

//this explicits the detail page of the company
//where a student can find Ongoing and
class CompanyDetailPage extends StatelessWidget {
  final Company company;
  final String source;

  const CompanyDetailPage(
      {super.key, required this.company, required this.source});

  //fetch internships using model company existing method
  //then filter it by rules:
  //generic students can only see CVCollection internships
  //the student with matching id can se also Interviewing, Ongoing and completed internships
  Future<List<Internship>> _fetchInternships() async {
    List<Internship> companyInternships =
        await Internship.getByCompany(company.uid);

    if (source == "student_homepage") {
      List<Internship> filteredInternships = companyInternships
          .where((internship) => internship.status == 'CVcollection')
          .toList();
      print(filteredInternships);
      //add ongoing internship of the current student
      filteredInternships.add(companyInternships
          .where((internship) =>
              internship.status == 'Ongoing' &&
              internship.employee == getCurrentUserId())
          .toList()
          .first);
      //add Interviewing internships of the current user
      filteredInternships.addAll(companyInternships
          .where((internship) =>
              internship.status == 'Interviewing' &&
              internship.employee == getCurrentUserId())
          .toList());
      return filteredInternships;
    }
    return companyInternships;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //set the AppBar title to "Company Details".
        title: const Text('Company Details'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //name of company
            Text(
              'Name: ${company.name}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            //location
            Text(
              'Location: ${company.location}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            //email
            Text(
              'Contact Email: ${company.email}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            //webpage
            WebpageHyperlink(webpage: company.webpage),
            const SizedBox(height: 20),
            //list of available internships of the company
            Expanded(
              child: FutureBuilder<List<Internship>>(
                //fetch internships
                future: _fetchInternships(),
                builder: (context, snapshot) {
                  //handle errors in the snapshot
                  print("snapshot ${snapshot.data}");
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator()); // loading data.
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                        child: Text('No internships available.'));
                  }

                  final internships = snapshot.data!; // (! is the null assert operator)
                  //build the internships list
                  return ListView.builder(
                    itemCount: internships.length,
                    itemBuilder: (context, index) {
                      final internship = internships[index];
                      //uses existing tiles method to show the internships tiles
                      return InternshipTile(
                          internship: internship,
                          onTap: () async {
                            bool isStudent = await currentUserIsStudent();
                            // Page of the internship changes a little if you are a student
                            // since you need to be able to apply.
                            //logic to redirect correctly
                            if (isStudent) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => InternshipDetailPage(
                                      internship: internship,
                                      studentId: getCurrentUserId()),
                                ),
                              );
                            }
                            else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => universityInternshipMonitor(
                                      internship: internship),
                                ),
                              );

                            }
                          });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
