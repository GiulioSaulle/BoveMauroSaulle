import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

class StudentCVPage extends StatefulWidget {
  const StudentCVPage({Key? key}) : super(key: key);

  @override
  State<StudentCVPage> createState() => _StudentCVPageState();
}

class _StudentCVPageState extends State<StudentCVPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();
  final TextEditingController _attitudesController = TextEditingController();

  List<String> _experiences = [];
  List<String> _skills = [];
  List<String> _attitudes = [];
  String? _cvMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCVData();
  }

  Future<void> _fetchCVData() async {
    User? user = _auth.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('student').doc(user.uid).get();

      if (snapshot.exists) {
        Map<String, dynamic> data = snapshot.data()?['cv'] ?? {};
        setState(() {
          _experiences = List<String>.from(data['experience'] ?? []);
          _skills = List<String>.from(data['skills'] ?? []);
          _attitudes = List<String>.from(data['attitudes'] ?? []);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching CV data: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateCVData() async {
    if (_formKey.currentState!.validate()) {
      User? user = _auth.currentUser;
      if (user == null) return;

      setState(() {
        _isLoading = true;
      });

      Map<String, dynamic> updatedCV = {
        'experience': _experiences,
        'skills': _skills,
        'attitudes': _attitudes,
      };

      try {
        await FirebaseFirestore.instance
            .collection('student')
            .doc(user.uid)
            .update({'cv': updatedCV});

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CV updated successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating CV: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _uploadPDF() async {
    setState(() {
      _isLoading = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        String? path = result.files.single.path;
        User? user = _auth.currentUser;

        if (user == null || path == null) return;

        File file = File(path);
        List<int> fileBytes = await file.readAsBytes();
        String base64File = base64Encode(fileBytes);

        await FirebaseFirestore.instance
            .collection('student')
            .doc(user.uid)
            .update({'cv.curriculum': base64File});

        setState(() {
          _cvMessage = "CV uploaded successfully!";
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("CV uploaded successfully!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to upload CV: $e")),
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
        title: Text("Modify CV"),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Experience
              Text(
                'Experience:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ..._experiences.map((experience) => ListTile(
                title: Text('- $experience'),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      _experiences.remove(experience);
                    });
                  },
                ),
              )),
              TextFormField(
                controller: _experienceController,
                decoration: InputDecoration(hintText: 'Add experience'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_experienceController.text.isNotEmpty) {
                    setState(() {
                      _experiences.add(_experienceController.text.trim());
                      _experienceController.clear();
                    });
                  }
                },
                child: Text('Add Experience'),
              ),
              SizedBox(height: 16),

              // Skills
              Text(
                'Skills:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ..._skills.map((skill) => ListTile(
                title: Text('- $skill'),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      _skills.remove(skill);
                    });
                  },
                ),
              )),
              TextFormField(
                controller: _skillsController,
                decoration: InputDecoration(hintText: 'Add skill'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_skillsController.text.isNotEmpty) {
                    setState(() {
                      _skills.add(_skillsController.text.trim());
                      _skillsController.clear();
                    });
                  }
                },
                child: Text('Add Skill'),
              ),
              SizedBox(height: 16),

              // Attitudes
              Text(
                'Attitudes:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ..._attitudes.map((attitude) => ListTile(
                title: Text('- $attitude'),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      _attitudes.remove(attitude);
                    });
                  },
                ),
              )),
              TextFormField(
                controller: _attitudesController,
                decoration: InputDecoration(hintText: 'Add attitude'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_attitudesController.text.isNotEmpty) {
                    setState(() {
                      _attitudes.add(_attitudesController.text.trim());
                      _attitudesController.clear();
                    });
                  }
                },
                child: Text('Add Attitude'),
              ),
              SizedBox(height: 32),

              // PDF Upload
              ElevatedButton(
                onPressed: _uploadPDF,
                child: Text("Upload PDF Curriculum"),
              ),
              if (_cvMessage != null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    _cvMessage!,
                    style: TextStyle(color: Colors.green),
                  ),
                ),

              // Save Button
              ElevatedButton(
                onPressed: _updateCVData,
                child: Text("Save CV"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
