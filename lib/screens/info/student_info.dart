import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../decorators/drawers/student_drawer_mapper.dart';
import '../../models/student.dart';
import '../student_cv.dart';

class StudentInfo extends StatefulWidget {
  final Student student;

  const StudentInfo({Key? key, required this.student}) : super(key: key);

  @override
  State<StudentInfo> createState() => _StudentInfoState();
}

class _StudentInfoState extends State<StudentInfo> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _surnameController;
  late TextEditingController _emailController;
  late TextEditingController _enrollmentYearController;
  late TextEditingController _linkToWebpageController;
  late TextEditingController _universityController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _initializeStudentData();
  }

  void _initializeStudentData() {
    _nameController = TextEditingController(text: widget.student.name);
    _surnameController = TextEditingController(text: widget.student.surname);
    _emailController = TextEditingController(text: widget.student.email);
    _enrollmentYearController =
        TextEditingController(text: widget.student.enrollmentYear ?? '');
    _linkToWebpageController =
        TextEditingController(text: widget.student.webpage ?? '');
    _universityController =
        TextEditingController(text: widget.student.university ?? '');
    _phoneController =
        TextEditingController(text: widget.student.phone ?? '');
    _bioController =
        TextEditingController(text: widget.student.bio ?? '');
  }

  Future<void> _updateStudentInfo() async {
    if (_formKey.currentState!.validate()) {
      Map<String, dynamic> updatedData = {
        'name': _nameController.text.trim(),
        'surname': _surnameController.text.trim(),
        'enrollmentYear': _enrollmentYearController.text.trim(),
        'linkToWebpage': _linkToWebpageController.text.trim(),
        'phone': _phoneController.text.trim(),
        'bio': _bioController.text.trim(),
      };

      try {
        await FirebaseFirestore.instance
            .collection('student')
            .doc(widget.student.uid)
            .update(updatedData);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Student data updated successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating student data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Student Info"),
      ),
      drawer: customDrawer(context, widget.student),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Name
              Text(
                'Name:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(hintText: 'Enter name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Name cannot be empty';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Surname
              Text(
                'Surname:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _surnameController,
                decoration: InputDecoration(hintText: 'Enter surname'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Surname cannot be empty';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Email
              Text(
                'Email:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                _emailController.text,
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16),

              // Enrollment Year
              Text(
                'Enrollment Year:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _enrollmentYearController,
                decoration: InputDecoration(hintText: 'Enter enrollment year'),
              ),
              SizedBox(height: 16),

              Text(
                'Link to Webpage:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _linkToWebpageController,
                decoration: InputDecoration(hintText: 'Enter link to webpage'),
              ),
              SizedBox(height: 32),

              Text(
                'University:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                _universityController.text,
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16),

              Text(
                'Phone:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(hintText: 'Enter phone number'),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),

              Text(
                'Bio:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _bioController,
                decoration: InputDecoration(hintText: 'Enter bio'),
                maxLines: 3,
              ),
              SizedBox(height: 32),


              // Update Button
              ElevatedButton(
                onPressed: _updateStudentInfo,
                child: Text('Update Information'),
              ),
              SizedBox(height: 16),

              // Navigate to Modify CV Page
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => StudentCVPage(student: widget.student)), //Redirect to StudentCVPage
                  );
                },
                child: Text('Modify CV'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ModifyCVPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Modify CV'),
      ),
      body: Center(
        child: Text('CV Modification Page'),
      ),
    );
  }
}