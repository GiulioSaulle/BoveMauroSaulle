import 'package:flutter/material.dart';
import 'package:location_picker_text_field/open_street_location_picker.dart';
import '../../decorators/drawers/student_drawer.dart';
import '../../models/student.dart';
import '../student_cv.dart';

//update the information of student by fetching and updating it in the db
//email is not editable
class StudentInfo extends StatefulWidget {
  final Student student;

  const StudentInfo({super.key, required this.student});

  @override
  State<StudentInfo> createState() => _StudentInfoState();
}

class _StudentInfoState extends State<StudentInfo> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _surnameController;
  late TextEditingController _enrollmentYearController;
  late TextEditingController _linkToWebpageController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  late TextEditingController _locationController;

  //initialize the data
  @override
  void initState() {
    super.initState();
    _initializeStudentData();
  }

  //initialize controllers
  void _initializeStudentData() {
    _nameController = TextEditingController(text: widget.student.name);
    _surnameController = TextEditingController(text: widget.student.surname);
    _enrollmentYearController = TextEditingController(text: widget.student.enrollmentYear ?? '');
    _linkToWebpageController = TextEditingController(text: widget.student.webpage ?? '');
    _phoneController = TextEditingController(text: widget.student.phone ?? '');
    _bioController = TextEditingController(text: widget.student.bio ?? '');
    _locationController = TextEditingController(text: widget.student.location ?? '');
  }

  //update db calling the model method
  Future<void> _updateStudentInfo() async {
    if (_formKey.currentState!.validate()) {
      Map<String, dynamic> updatedData = {
        'name': _nameController.text.trim(),
        'surname': _surnameController.text.trim(),
        'enrollmentYear': _enrollmentYearController.text.trim(),
        'linkToWebpage': _linkToWebpageController.text.trim(),
        'phone': _phoneController.text.trim(),
        'bio': _bioController.text.trim(),
        'location' : _locationController.text.trim(),
      };

      try {
        //call model method
        await widget.student.updateFirestore(updatedData);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student data updated successfully'),
          duration: Duration(seconds: 2)),
        );
        //error check
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating student data: $e')),
        );
      }
    }
  }

  //permits the user to interact with the controllers
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Info"),
        centerTitle: true,
      ),
      drawer: customDrawer(context, widget.student),
      body: Padding(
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

              //surname
              const Text(
                'Surname:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _surnameController,
                decoration: const InputDecoration(hintText: 'Enter surname'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Surname cannot be empty';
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
                widget.student.email,
                style: const TextStyle(fontSize: 16.0),
              ),
              const SizedBox(height: 16),

              //enrollment Year
              const Text(
                'Enrollment Year:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _enrollmentYearController,
                decoration: const InputDecoration(hintText: 'Enter enrollment year'),
              ),
              const SizedBox(height: 16),

              //webpage
              const Text(
                'Link to Webpage:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _linkToWebpageController,
                decoration: const InputDecoration(hintText: 'Enter link to webpage'),
              ),
              const SizedBox(height: 32),

              //university
              const Text(
                'University:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                widget.student.university,
                style: const TextStyle(fontSize: 16.0),
              ),
              const SizedBox(height: 16),

              //phone
              const Text(
                'Phone:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(hintText: 'Enter phone number'),
                keyboardType: TextInputType.phone,

              ),
              const SizedBox(height: 16),

              //bio
              const Text(
                'Bio:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                //for testing
                key: Key('bio'),
                controller: _bioController,
                decoration: const InputDecoration(hintText: 'Enter bio'),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              //location
              Container(
                child: LocationPicker(
                  label: "Location",
                  controller: _locationController,
                  onSelect: (data) {
                    _locationController.text = data.displayname;
                  },
                ),
              ),

              //update button
              ElevatedButton(
                onPressed: _updateStudentInfo,
                child: const Text('Update Information'),
              ),
              const SizedBox(height: 16),

              //navigate to Modify CV Page
              ElevatedButton(
                onPressed: () {
                  //redirect to StudentCVPage
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => StudentCVPage(
                            student:
                                widget.student)),
                  );
                },
                child: const Text('Modify CV'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}