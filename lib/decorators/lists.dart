import 'package:flutter/material.dart';
import 'package:swe2/services/utility_functions.dart';
import 'package:swe2/models/internship.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/models/university.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/models/company.dart';
import 'package:swe2/screens/details/company_details.dart';
import 'package:swe2/screens/details/university_details.dart';
import 'package:swe2/screens/internship/internship_company/internship_status_company.dart';
import 'package:swe2/screens/selection_process/internship_interview.dart';
import 'package:swe2/screens/internship/internship_student/internship_status_student.dart';
import 'package:swe2/screens/internship/internship_university/internship_monitor_uni.dart';
import 'package:swe2/screens/internship/internship_company/internship_application_company.dart';
import 'package:swe2/screens/details/student_details.dart';

//lists builder for the homepage
//lists selected through tiles
//it is able to refresh when needed (eg: when a new internship gets posted)
Widget buildInternshipList({required List<Internship> internships, required String searchQuery, required ScrollController scrollController, required BuildContext context, required String source,  required String studentId, VoidCallback? onRefresh }) {
  final filteredInternships = internships.where((internship) {
    final title = internship.title.toLowerCase();
    final description = internship.description.toLowerCase();
    return title.contains(searchQuery) || description.contains(searchQuery);
  }).toList();

  if (filteredInternships.isEmpty) {
    return const Center(child: Text('No results found.'));
  }

  return ListView.builder(
    controller: scrollController,
    itemCount: filteredInternships.length,
    padding: const EdgeInsets.all(16.0),
    itemBuilder: (context, index) {
      final internship = filteredInternships[index];
      return InternshipTile(
        internship: internship,
        onTap: () {
          if(source == "student_homepage"){
            Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InternshipDetailPage(
                internship: internship, studentId: studentId,
              ),
            ),
          );}
          //if university is requesting the page
          else if(source == "university_homepage"){
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => universityInternshipMonitor(
                  internship: internship,
                ),
              ),
            );}
          //if the company is requesting the page
          else {
            //if the status is CVcollection
            if(internship.status=='CVcollection'){
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CompanyInternshipStatus(
                  internship: internship,
                ),
              )
            ).then((value){
              if (value == true) {
                onRefresh!();
              }});}
            //if the status is Interviewing
            //fetch the internship interview page
            //then inside the page do the check
            //if this company is the same as the internship one
            else if (internship.status=='Interviewing'){
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CompanyInternshipInterview(
                      internship: internship,
                    ),
                  )
              ).then((value){
                if (value == true) {
                  onRefresh!();
                }
              });}
            //other states must be dealt in this page
            else {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InternshipCompanyDetailPage(
                        internship: internship, companyId: getCurrentUserId(),
                      ),
                    )
                ).then((value){
                  if (value == true) {
                    onRefresh!();
                  }
                });
              }
            }
          }
      );
    },
  );
}

//build company list
Widget buildCompanyList({required List<Company> companies, required String searchQuery, required String source}) {
  //filter by company
  final filteredCompanies = companies.where((company) {
    final name = company.name.toLowerCase();
    final location = company.location.toLowerCase();
    return name.contains(searchQuery) || location.contains(searchQuery);
  }).toList();

  //case is empty
  if (filteredCompanies.isEmpty) {
    return const Center(child: Text('No results found.'));
  }

  //build the list of companies
  return ListView.builder(
    itemCount: filteredCompanies.length,
    itemBuilder: (context, index) {
      final company = filteredCompanies[index];
      return CompanyTile(
        company: company,
        onTap: () {
          //company detail page
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CompanyDetailPage(company: company, source: source),
            ),
          );
        },
      );
    },
  );
}

//build student list
Widget buildStudentList({ required List<Student> students, required String searchQuery, required String source, required String companyId}) {
  final filteredStudents = students.where((student) {
    final name = student.name.toLowerCase();
    final email = student.email.toLowerCase();
    return name.contains(searchQuery) || email.contains(searchQuery);
  }).toList();

  if (filteredStudents.isEmpty) {
    return const Center(child: Text('No results found.'));
  }

  return ListView.builder(
    itemCount: filteredStudents.length,
    itemBuilder: (context, index) {
      final student = filteredStudents[index];
      return StudentTile(
        student: student,
        onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StudentDetailPage(
                  studentId: student.uid,
                  source: source,
                  companyId: companyId,
                ),
              ),
            );
        },
      );
    },
  );
}

//build university list
Widget buildUniversityList({required List<University> universities, required String searchQuery}) {
  final filteredUniversities = universities.where((university) {
    final name = university.name.toLowerCase();
    final location = university.location.toLowerCase();
    return name.contains(searchQuery) || location.contains(searchQuery);
  }).toList();

  if (filteredUniversities.isEmpty) {
    return const Center(child: Text('No results found.'));
  }

  return ListView.builder(
    itemCount: filteredUniversities.length,
    itemBuilder: (context, index) {
      final university = filteredUniversities[index];
      return UniversityTile(
        university: university,
        onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UniversityDetailPage(university: university),
          ),
        );
        },
      );
    },
  );
}
