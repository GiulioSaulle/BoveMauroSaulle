import 'package:flutter/material.dart';
import 'package:location_picker_text_field/open_street_location_picker.dart';
import '../../decorators/drawers/student_drawer.dart';
import '../../models/student.dart';
import '../student_cv.dart';

//update the information of student by fetching and updating it in the db
//email is not editable
class StudentInfo extends StatefulWidget {
  final Student student;

  const StudentInfo({Key? key, required this.student}) : super(key: key);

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
          SnackBar(content: Text('Student data updated successfully')),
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
        title: Text("Student Info"),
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

              //surname
              Text(
                'Surname:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _surnameController,
                decoration: InputDecoration(hintText: 'Enter surname'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Surname cannot be empty';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              //email
              Text(
                'Email:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                widget.student.email,
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16),

              //enrollment Year
              Text(
                'Enrollment Year:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _enrollmentYearController,
                decoration: InputDecoration(hintText: 'Enter enrollment year'),
              ),
              SizedBox(height: 16),

              //webpage
              Text(
                'Link to Webpage:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _linkToWebpageController,
                decoration: InputDecoration(hintText: 'Enter link to webpage'),
              ),
              SizedBox(height: 32),

              //university
              Text(
                'University:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                widget.student.university,
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16),

              //phone
              Text(
                'Phone:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(hintText: 'Enter phone number'),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),

              //bio
              Text(
                'Bio:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _bioController,
                decoration: InputDecoration(hintText: 'Enter bio'),
                maxLines: 3,
              ),
              SizedBox(height: 32),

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
                child: Text('Update Information'),
              ),
              SizedBox(height: 16),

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
                child: Text('Modify CV'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}