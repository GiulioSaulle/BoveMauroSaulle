import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'dart:io';

class StudentInfo extends StatefulWidget {
  @override
  State<StudentInfo> createState() => _StudentInfoState();
}

class _StudentInfoState extends State<StudentInfo> {
  //TODO make this a global value => create class user type STUDENT
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;
  String? _cvMessage;
  File? _pdfFile;


  Future<void> _uploadCV() async {
    setState(() {
      _isLoading = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
      if (result != null) {
        String? path = result.files.single.path;

        User? user = _auth.currentUser;
        if (user == null || path == null) return;

        //pdf to
        //Base64 conversion
        File file = File(path);
        List<int> fileBytes = await file.readAsBytes();
        String base64File = base64Encode(fileBytes);

        // Salva il CV in Firestore
        await FirebaseFirestore.instance.collection('student').doc(user.uid).set({
          'cv': base64File,
        }, SetOptions(merge: true));

        setState(() {
          _cvMessage = "CV uploaded successfully!";
        });

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("CV uploaded successfully!")));
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to upload CV")));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadCV() async {
    setState(() {
      _isLoading = true;
    });

    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      //download CV base64 from server
      DocumentSnapshot snapshot = await FirebaseFirestore.instance.collection('student').doc(user.uid).get();
      String? base64CV = snapshot['cv'];

      if (base64CV != null) {
        //base64->pdf
        List<int> bytes = base64Decode(base64CV);
        Directory tempDir = await getTemporaryDirectory();
        File file = File('${tempDir.path}/cv.pdf');
        await file.writeAsBytes(bytes);

        setState(() {
          _pdfFile = file;
        });
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to load CV")));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  Future<void> _extractTextFromPDF() async {
    if (_pdfFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("No CV loaded")));
      return;
    }

    //TODO this could be implemented on server with dedicated API to do the matching part
    //pdf_text get text
    //final pdfText = await PDFDoc.fromPath(_pdfFile!.path);
    //String text = await pdfText.text;

    // Mostra il testo estratto
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Extracted Text"),
        //content: SingleChildScrollView(child: Text(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Close"),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Upload CV"),
      ),
      body: Center(
        child: _isLoading
            ? CircularProgressIndicator()
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _uploadCV,
              child: Text("Upload CV"),
            ),
            if (_cvMessage != null)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(_cvMessage!),
              ),
          ],
        ),
      ),
    );
  }
}
