import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/company.dart';

class CompanyInfo extends StatefulWidget {
  final Company company;

  CompanyInfo({super.key, required this.company});

  @override
  State<CompanyInfo> createState() => _CompanyInfoState();
}

class _CompanyInfoState extends State<CompanyInfo> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _webpageController;
  //late TextEditingController _locationController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.company.name);
    _emailController = TextEditingController(text: widget.company.email);
    _webpageController = TextEditingController(text: widget.company.webpage);
    //_locationController = TextEditingController(text: widget.company.location);
  }

  Future<void> _updateFirestore() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      Map<String, dynamic> updatedData = {
        'name': _nameController.text.trim(),
        'webpage': _webpageController.text.trim(),
        //'location': _locationController.text.trim(),
      };

      try {
        await widget.company.updateFirestore(updatedData);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Company data updated successfully')),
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
        title: Text("Company Info"),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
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

              Text(
                'Email:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                widget.company.email,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 16),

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
              //update Button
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
