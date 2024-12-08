import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'dart:io';

class StudentInfo extends StatefulWidget {
  const StudentInfo({Key? key}) : super(key: key);

  @override
  State<StudentInfo> createState() => _StudentInfoState();
}

class _StudentInfoState extends State<StudentInfo> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _linkToWebpageController;
  late TextEditingController _enrollmentYearController;

  bool _isLoading = false;
  String? _cvMessage;
  File? _pdfFile;

  @override
  void initState() {
    super.initState();
    // Load initial student data from Firestore (mock data here for demonstration)
    _nameController = TextEditingController(text: "John Doe");
    _linkToWebpageController = TextEditingController(text: "https://example.com");
    _enrollmentYearController = TextEditingController(text: "2023");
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
        'linkToWebpage': _linkToWebpageController.text.trim(),
        'enrollmentYear': _enrollmentYearController.text.trim(),
      };

      try {
        await FirebaseFirestore.instance
            .collection('student')
            .doc(user.uid)
            .update(updatedData);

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

  Future<void> _uploadCV() async {
    setState(() {
      _isLoading = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform
          .pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
      if (result != null) {
        String? path = result.files.single.path;

        User? user = _auth.currentUser;
        if (user == null || path == null) return;

        // Base64 encode the file
        File file = File(path);
        List<int> fileBytes = await file.readAsBytes();
        String base64File = base64Encode(fileBytes);

        // Save the CV in Firestore
        await FirebaseFirestore.instance.collection('student').doc(user.uid).set({
          'cv': base64File,
        }, SetOptions(merge: true));

        setState(() {
          _cvMessage = "CV uploaded successfully!";
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("CV uploaded successfully!")),
        );
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to upload CV")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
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
              SizedBox(height: 32),

              // Update Button
              ElevatedButton(
                onPressed: _updateStudentInfo,
                child: Text('Update Information'),
              ),
              SizedBox(height: 32),

              // CV Upload Button
              ElevatedButton(
                onPressed: _uploadCV,
                child: Text("Upload CV"),
              ),
              if (_cvMessage != null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    _cvMessage!,
                    style: TextStyle(color: Colors.green),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
