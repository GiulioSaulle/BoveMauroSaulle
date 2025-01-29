import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:swe2/decorators/drawers/student_drawer.dart';
import 'package:swe2/models/student.dart';

//this is used to modify cv by student
class StudentCVPage extends StatefulWidget {
  final Student student;

  const StudentCVPage({super.key, required this.student});

  @override
  State<StudentCVPage> createState() => _StudentCVPageState();
}

class _StudentCVPageState extends State<StudentCVPage> {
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
    _initializeCVData();
  }

  //initialize list data
  void _initializeCVData() async{
    try {
      final updatedStudent = await Student.fetchStudent(widget.student.uid);

      setState(() {
        _experiences = List<String>.from(updatedStudent.cv['experience'] ?? []);
        _skills = List<String>.from(updatedStudent.cv['skills'] ?? []);
        _attitudes = List<String>.from(updatedStudent.cv['attitudes'] ?? []);
      });
    }catch (e){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching CV data: $e')),);
    }
  }

  //update cv data with ones from db
  Future<void> _updateCVData() async {
    if (_formKey.currentState!.validate()) {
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
            .doc(widget.student.uid)
            .update({'cv': updatedCV});

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV updated successfully')),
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

  //upload the cv from button
  //THE MAXIMUM SIZE IS 1 MB
  Future<void> _uploadPDF() async {
    setState(() {
      _isLoading = true;
    });

    try {
      //THIS WORKS ON ANDROID NOT IN WEB
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result != null) {
        String? path = result.files.single.path;

        if (path == null) return;

        File file = File(path);
        List<int> fileBytes = await file.readAsBytes();
        String base64File = base64Encode(fileBytes);

        await FirebaseFirestore.instance
            .collection('student')
            .doc(widget.student.uid)
            .update({'cv.curriculum': base64File});

        setState(() {
          _cvMessage = "CV uploaded successfully!";
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("CV uploaded successfully!")),
        );
      }
    } catch (e) {
      print(e);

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
        title: const Text("Modify CV"),
      ),
      drawer: customDrawer(context, widget.student),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    //experience
                    const Text(
                      'Experience:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ..._experiences.map((experience) => ListTile(
                          title: Text('- $experience'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _experiences.remove(experience);
                              });
                            },
                          ),
                        )),
                    TextFormField(
                      key: const Key('experienceField'),
                      controller: _experienceController,
                      decoration:
                          const InputDecoration(hintText: 'Add experience'),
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
                      child: const Text('Add Experience'),
                    ),
                    const SizedBox(height: 16),

                    //skills
                    const Text(
                      'Skills:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ..._skills.map((skill) => ListTile(
                          title: Text('- $skill'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _skills.remove(skill);
                              });
                            },
                          ),
                        )),
                    TextFormField(
                      key: const Key('skillField'),
                      controller: _skillsController,
                      decoration: const InputDecoration(hintText: 'Add skill'),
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
                      child: const Text('Add Skill'),
                    ),
                    const SizedBox(height: 16),

                    //attitudes
                    const Text(
                      'Attitudes:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ..._attitudes.map((attitude) => ListTile(
                          title: Text('- $attitude'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _attitudes.remove(attitude);
                              });
                            },
                          ),
                        )),
                    TextFormField(
                      key: const Key('attitudeField'),
                      controller: _attitudesController,
                      decoration:
                          const InputDecoration(hintText: 'Add attitude'),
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
                      child: const Text('Add Attitude'),
                    ),
                    const SizedBox(height: 32),

                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // PDF Upload
                            Flexible(
                              child: ElevatedButton(
                                onPressed: _uploadPDF,
                                child: const Text("Upload PDF\n Curriculum"),
                              ),
                            ),
                            // Save Button
                            Flexible(
                              child: ElevatedButton(
                                onPressed: _updateCVData,
                                child: const Text("Save CV"),
                              ),
                            ),
                          ],
                        ),
                        if (_cvMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _cvMessage!,
                                  style: const TextStyle(color: Colors.green),
                                  maxLines: 2, // Allow 2 lines if needed
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
