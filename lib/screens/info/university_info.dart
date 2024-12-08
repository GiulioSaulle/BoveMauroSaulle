import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/university.dart';
import 'dart:convert';
import 'dart:io';

import 'package:swe2/models/university.dart';

class universityInfo extends StatefulWidget {
  final University university;

  universityInfo({super.key, required this.university});

  @override
  State<universityInfo> createState() => _universityInfoState();
}

class _universityInfoState extends State<universityInfo> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();


  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _webpageController;
  late TextEditingController _locationController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data
    _nameController = TextEditingController(text: widget.university.name);
    _emailController = TextEditingController(text: widget.university.email);
    _webpageController =
        TextEditingController(text: widget.university.webpage);
    _locationController =
        TextEditingController(text: widget.university.location);
  }

  Future<void> _updateFirestore() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      Map<String, dynamic> updatedData = {
        'name': _nameController.text.trim(),
        'webpage': _webpageController.text.trim(),
        'location': _locationController.text.trim(),
      };

      try {
        await widget.university.updateFirestore(updatedData);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('University data updated successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating data: $e')),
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
        title: Text("University Info"),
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

              // Email
              Text(
                'Email:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                widget.university.email,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 16),

              // Webpage
              Text(
                'Webpage:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _webpageController,
                decoration: InputDecoration(hintText: 'Enter webpage'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Webpage cannot be empty';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Location
              Text(
                'Location:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(hintText: 'Enter location'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Location cannot be empty';
                  }
                  return null;
                },
              ),
              SizedBox(height: 32),

              // Update Button
              ElevatedButton(
                onPressed: _updateFirestore,
                child: Text('Update Information'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
