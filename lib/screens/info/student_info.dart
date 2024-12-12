import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../student_cv.dart';

class StudentInfo extends StatefulWidget {
  const StudentInfo({Key? key}) : super(key: key);

  @override
  State<StudentInfo> createState() => _StudentInfoState();
}

class _StudentInfoState extends State<StudentInfo> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _surnameController;
  late TextEditingController _emailController;
  late TextEditingController _enrollmentYearController;
  late TextEditingController _linkToWebpageController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeStudentData();
  }

  Future<void> _initializeStudentData() async {
    User? user = _auth.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('student').doc(user.uid).get();

      if (snapshot.exists) {
        Map<String, dynamic> data = snapshot.data()!;
        _nameController = TextEditingController(text: data['name'] ?? '');
        _surnameController = TextEditingController(text: data['surname'] ?? '');
        _emailController = TextEditingController(text: data['email'] ?? '');
        _enrollmentYearController =
            TextEditingController(text: data['enrollmentYear']?.toString() ?? '');
        _linkToWebpageController =
            TextEditingController(text: data['linkToWebpage'] ?? '');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading student data: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStudentInfo() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      User? user = _auth.currentUser;
      if (user == null) return;

      Map<String, dynamic> updatedData = {
        'name': _nameController.text.trim(),
        'surname': _surnameController.text.trim(),
        'enrollmentYear': _enrollmentYearController.text.trim(),
        'linkToWebpage': _linkToWebpageController.text.trim(),
      };

      try {
        await FirebaseFirestore.instance.collection('student').doc(user.uid).update(updatedData);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Student data updated successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating student data: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Student Info"),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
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
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enrollment year cannot be empty';
                  }
                  if (!RegExp(r'^\d{4}$').hasMatch(value)) {
                    return 'Enter a valid year (e.g., 2023)';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Link to Webpage
              Text(
                'Link to Webpage:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _linkToWebpageController,
                decoration: InputDecoration(hintText: 'Enter link to webpage'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Link to webpage cannot be empty';
                  }
                  return null;
                },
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
                onPressed: (){ Navigator.push(context,
                  MaterialPageRoute(builder: (context) => StudentCVPage()), //Redirect to StudentCVPage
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
