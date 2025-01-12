  import 'package:flutter/material.dart';
  import 'package:intl/intl.dart';
  import '../../../models/internship.dart';
  import '../../../models/company.dart';
  import '../../home/company_homepage.dart';

  //this page is used for internship creation by the company
  class CreateInternshipPage extends StatefulWidget {
    final Company company;

    const CreateInternshipPage({Key? key, required this.company}) : super(key: key);
  
    @override
    State<CreateInternshipPage> createState() => _CreateInternshipPageState();
  }
  
  class _CreateInternshipPageState extends State<CreateInternshipPage> {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController _titleController = TextEditingController();
    final TextEditingController _descriptionController = TextEditingController();
    final TextEditingController _applicationDomainController = TextEditingController();
    final TextEditingController _taskController = TextEditingController();
    final List<String> _tasks = [];
    String _selectedStatus = Internship.statuses.first;
    DateTime _startingDate = DateTime.now();
    DateTime? _endingDate;
    int? _monthsToAdd;
    DateTime _cvCollectionDeadline = DateTime.now();

    Future<void> _submitInternship() async {
      //check on given date
      if (_cvCollectionDeadline.isAfter(_startingDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('CV Collection Deadline cannot be after the Starting Date!'),
            backgroundColor: Colors.red,
          ),
        );
        //stop the submission process
        return;
      }

      //
      if (_formKey.currentState!.validate()) {
        try {
          final endingDate = _monthsToAdd != null
              ? DateTime(_startingDate.year, _startingDate.month + _monthsToAdd!, _startingDate.day)
              : _endingDate;
  
          final internship = Internship(
            id: '',
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            applicationDomain: _applicationDomainController.text.trim(),
            tasks: _tasks,
            startingDate: _startingDate,
            endingDate: endingDate!,
            creationDate: DateTime.now(),
            cvCollectionDeadline: _cvCollectionDeadline,
            status: _selectedStatus,
            companyId: widget.company.uid,
            companyName: widget.company.name,
            applications: [],
            employee: '',
          );

          await internship.create(widget.company.uid);

          //TODO refetch the internships to the homepage after updating it

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Internship created successfully!')),
          );



          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => CompanyHomePage(company: widget.company,)),
          );

        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error creating internship: $e')),
          );
        }
      }
    }
  
    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Create Internship'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(labelText: 'Title'),
                  validator: (value) => value == null || value.isEmpty ? 'Title is required' : null,
                ),
                SizedBox(height: 16),
  
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(labelText: 'Description'),
                  validator: (value) => value == null || value.isEmpty ? 'Description is required' : null,
                  maxLines: 3,
                ),
                SizedBox(height: 16),
  
                TextFormField(
                  controller: _applicationDomainController,
                  decoration: InputDecoration(labelText: 'Application Domain'),
                  validator: (value) => value == null || value.isEmpty ? 'Application domain is required' : null,
                ),
                SizedBox(height: 16),
  
                Text('Tasks:', style: TextStyle(fontWeight: FontWeight.bold)),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _tasks
                      .map(
                        (task) => Chip(
                      label: Text(task),
                      deleteIcon: Icon(Icons.close),
                      onDeleted: () => setState(() {
                        _tasks.remove(task);
                      }),
                    ),
                  )
                      .toList(),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _taskController,
                        decoration: InputDecoration(hintText: 'Add task'),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add),
                      onPressed: () {
                        if (_taskController.text.trim().isNotEmpty) {
                          setState(() {
                            _tasks.add(_taskController.text.trim());
                            _taskController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16),
  
                ListTile(
                  title: Text('Starting Date: ${DateFormat.yMMMd().format(_startingDate)}'),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    DateTime? date = await showDatePicker(
                      context: context,
                      initialDate: _startingDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      setState(() {
                        _startingDate = date;
                      });
                    }
                  },
                ),
                SizedBox(height: 16),
  
                ListTile(
                  title: Text(_monthsToAdd != null
                      ? 'Ending Date: ${DateFormat.yMMMd().format(DateTime(_startingDate.year, _startingDate.month + _monthsToAdd!, _startingDate.day))} (by adding months)'
                      : 'Ending Date: ${_endingDate != null ? DateFormat.yMMMd().format(_endingDate!) : 'Not set'}'),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    DateTime? date = await showDatePicker(
                      context: context,
                      initialDate: _startingDate,
                      firstDate: _startingDate,
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      setState(() {
                        _endingDate = date;
                        _monthsToAdd = null;
                      });
                    }
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Or add months to starting date'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _monthsToAdd = int.tryParse(value);
                      _endingDate = null;
                    });
                  },
                ),
                SizedBox(height: 16),

                ListTile(
                  title: Text('CV Collection Deadline: ${DateFormat.yMMMd().format(_cvCollectionDeadline)}'),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    DateTime? date = await showDatePicker(
                      context: context,
                      initialDate: _cvCollectionDeadline,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      setState(() {
                        _cvCollectionDeadline = date;
                      });
                    }
                  },
                ),

                SizedBox(height: 16),
  
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  items: Internship.statuses.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                  },
                  decoration: InputDecoration(labelText: 'Status'),
                ),
                SizedBox(height: 32),
  
                ElevatedButton(
                  onPressed: _submitInternship,
                  child: Text('Create Internship'),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
