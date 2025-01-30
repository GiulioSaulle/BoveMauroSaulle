import 'dart:io';
import '../../services/web_helper/web_helper_stub.dart'
if (dart.library.html) '../../services/web_helper/web_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:swe2/decorators/drawers/student_drawer.dart';
import 'package:swe2/models/student.dart';

import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';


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
  /*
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

   */

  Future<void> _uploadPDF() async {
    //open file picker
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    //check file
    if (result == null) {
      print("no file selected.");
      return;
    }

    //defined correct bucket & upload to storage
    //if your bucket is different change it
    //BUT REMEMBER to update CORS permits
    FirebaseStorage storage = FirebaseStorage.instanceFor(bucket: 'gs://sandc-a6d1a');
    String fileName = "${DateTime.now().millisecondsSinceEpoch}.pdf";
    Reference ref = storage.ref("pdfs/${widget.student.uid}/$fileName");

    UploadTask uploadTask;

    try {
      if (kIsWeb) {
        //This is for web
        Uint8List? fileBytes = result.files.first.bytes;

        if (fileBytes == null || fileBytes.isEmpty) {
          print("error: file bytes are null or empty.");
          return;
        }

        print("file size: ${fileBytes.length} bytes");

        //Use Blob to upload data
        uploadTask = WebHelper.uploadPdf(ref, fileBytes, fileName);
      } else {
        //This is for mobile
        String? filePath = result.files.single.path;

        if (filePath == null) {
          print("error: file path is null.");
          return;
        }

        File file = File(filePath);
        print("file path: $filePath");
        uploadTask = ref.putFile(file);
      }

      //monitor progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        double progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        print("⏳ upload progress: ${progress.toStringAsFixed(2)}% ⏳");
      }, onError: (error) {
        print("upload error: $error");
      });

      //check completed task
      TaskSnapshot snapshot = await uploadTask;
      if (snapshot.state == TaskState.success) {
        print("upload completed successfully!");

        //This is the url of the file updated
        String downloadURL = await snapshot.ref.getDownloadURL();
        print("file URL: $downloadURL");

        // Display success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("CV uploaded successfully!")),
        );

        //store url in db
        await FirebaseFirestore.instance.collection('student')
            .doc(widget.student.uid)
            .update({
          'cv.curriculum': downloadURL,
        });

      } else {
        print("upload failed. Final state: ${snapshot.state}");
      }
    } catch (e) {
      print("error during upload: $e");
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
