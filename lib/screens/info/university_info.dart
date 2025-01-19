import 'package:flutter/material.dart';
import '../../models/university.dart';

//update the information of university by fetching and updating it in the db
//email is not editable
class UniversityInfo extends StatefulWidget {
  final University university;

  const UniversityInfo({super.key, required this.university});

  @override
  State<UniversityInfo> createState() => _UniversityInfoState();
}

class _UniversityInfoState extends State<UniversityInfo> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _webpageController;
  late TextEditingController _locationController;
  bool _isLoading = false;

  //initialize the data
  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data
    _initializeUniversityData();
  }

  //initialize controllers
  void _initializeUniversityData() {
    _nameController = TextEditingController(text: widget.university.name);
    _webpageController = TextEditingController(text: widget.university.webpage ?? '');
    _locationController = TextEditingController(text: widget.university.location ?? '');
  }

  //update db calling the model method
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
        //call model method
        await widget.university.updateFirestore(updatedData);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('University data updated successfully')),
        );
        //error check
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

  //permits the user to interact with the controllers
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("University Info"),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    //name
                    const Text(
                      'Name:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(hintText: 'Enter name'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Name cannot be empty';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    //email
                    const Text(
                      'Email:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      widget.university.email,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),

                    //webpage
                    const Text(
                      'Webpage:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextFormField(
                      key: Key('webpage'),
                      controller: _webpageController,
                      decoration: const InputDecoration(hintText: 'Enter webpage'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Webpage cannot be empty';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    //location
                    const Text(
                      'Location:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(hintText: 'Enter location'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Location cannot be empty';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    //update button
                    ElevatedButton(
                      onPressed: _updateFirestore,
                      child: const Text('Update Information'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
