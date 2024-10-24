import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/drawer_mapper.dart';

class HomePage extends StatefulWidget {
  User? user;

  HomePage({super.key, this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  bool _cvExists = false;
  String _cvUrl = '';
  bool _isUploading = false;
  final PageController _pageController = PageController(viewportFraction: 0.8);

  @override
  void initState() {
    super.initState();
    _checkForCV();
  }

  Future<void> _checkForCV() async {
    DocumentSnapshot userDoc = await _firestore.collection('users').doc(widget.user?.uid).get();
    if (userDoc.exists && userDoc['cvUrl'] != null) {
      setState(() {
        _cvExists = true;
        _cvUrl = userDoc['cvUrl'];
      });
    }
  }

  Future<void> _uploadCV() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null) {
      File file = File(result.files.single.path!);
      setState(() {
        _isUploading = true;
      });

      try {
        // Upload the file to Firebase Storage
        String fileName = '${widget.user?.uid}/cv.pdf';
        UploadTask task = _storage.ref().child(fileName).putFile(file);
        TaskSnapshot snapshot = await task;

        // Get the download URL of the uploaded file
        String downloadUrl = await snapshot.ref.getDownloadURL();

        // Store the CV URL in Firestore
        await _firestore.collection('users').doc(widget.user?.uid).set({
          'cvUrl': downloadUrl,
        });

        setState(() {
          _cvExists = true;
          _cvUrl = downloadUrl;
        });
      } catch (e) {
        print("Error uploading CV: $e");
      } finally {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Widget _buildCVSection() {
    if (_cvExists) {
      return Column(
        children: [
          Text(
            'Your CV is uploaded!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Text(
            'Here are some tips to improve your CV:',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 10),
          ..._buildTips(),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Optionally, open the CV using the URL
              // Launch URL or show it in a webview
            },
            child: const Text('View CV'),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          Text(
            'You have not uploaded a CV yet.',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _isUploading
              ? const CircularProgressIndicator()
              : ElevatedButton(
            onPressed: _uploadCV,
            child: const Text('Upload CV'),
          ),
        ],
      );
    }
  }

  List<Widget> _buildTips() {
    // Example CV improvement tips
    List<String> tips = [
      "Use a clean, professional format.",
      "Include only relevant experience.",
      "Tailor your CV to the job you're applying for.",
      "Highlight achievements, not just responsibilities.",
      "Keep it concise, ideally 1-2 pages."
    ];

    return tips.map((tip) => Text('- $tip')).toList();
  }

  @override
  Widget build(BuildContext context) {
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.black, size: deviceHeight * 0.05),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text('Home'),
      ),
      drawer: customDrawer(context),
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: deviceWidth * 0.1, vertical: deviceHeight * 0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome to the S&C Platform!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            _buildCVSection(),
          ],
        ),
      ),
    );
  }
}
