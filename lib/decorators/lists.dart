import 'package:flutter/material.dart';
import '../../models/internship.dart';
import '../../models/student.dart';
import '../../models/university.dart';
import '../../decorators/tiles.dart';
import '../models/company.dart';
import '../screens/details/company_details.dart';
import '../screens/details/university_details.dart';
import '../screens/home/company_homepage.dart';
import '../screens/selection_process/internship_interview.dart';
import '../screens/internship/internship_student/internship_status_student.dart';
import '../screens/internship/internship_university/internship_monitor_uni.dart';
import '../screens/internship/internship_company/internship_status_company.dart';
import '../screens/details/student_details.dart';

//lists builder for the homepage
//lists selected through tiles
Widget buildInternshipList({required List<Internship> internships, required String searchQuery, required ScrollController scrollController, required BuildContext context, required String source,  required String studentId, VoidCallback? onRefresh}) {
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
          else if(source == "university_homepage"){
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => universityInternshipMonitor(
                  internship: internship,
                ),
              ),
            );}
          else {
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
            }
          }
      );
    },
  );
}

//build company list
Widget buildCompanyList({required List<Company> companies, required String searchQuery, required String source}) {
  final filteredCompanies = companies.where((company) {
    final name = company.name.toLowerCase();
    final location = company.location.toLowerCase();
    return name.contains(searchQuery) || location.contains(searchQuery);
  }).toList();

  if (filteredCompanies.isEmpty) {
    return const Center(child: Text('No results found.'));
  }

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
          //if(source == "company_homepage"){
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StudentDetailPage(
                  studentName: student.name,
                  source: source,
                  companyId: companyId,
                ),
              ),
            );
          //}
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
