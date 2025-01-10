import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../models/internship.dart';

class EditInternshipPage extends StatefulWidget {
  final Internship internship;

  const EditInternshipPage({Key? key, required this.internship}) : super(key: key);

  @override
  State<EditInternshipPage> createState() => _EditInternshipPageState();
}

class _EditInternshipPageState extends State<EditInternshipPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _applicationDomainController;
  late TextEditingController _taskController;
  late List<String> _tasks;
  late String _selectedStatus;
  late DateTime _startingDate;
  late DateTime? _endingDate;
  late DateTime _cvCollectionDeadline;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data
    _titleController = TextEditingController(text: widget.internship.title);
    _descriptionController = TextEditingController(text: widget.internship.description);
    _applicationDomainController = TextEditingController(text: widget.internship.applicationDomain);
    _taskController = TextEditingController();
    _tasks = List.from(widget.internship.tasks);
    _selectedStatus = widget.internship.status;
    _startingDate = widget.internship.startingDate;
    _endingDate = widget.internship.endingDate;
    _cvCollectionDeadline = widget.internship.cvCollectionDeadline;
  }

  Future<void> _updateInternship() async {
    if (_formKey.currentState!.validate()) {
      try {
        final updatedInternship = {
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'applicationDomain': _applicationDomainController.text.trim(),
          'tasks': _tasks,
          'startingDate': Timestamp.fromDate(_startingDate),
          'endingDate': Timestamp.fromDate(_endingDate!),
          'cvCollectionDeadline': Timestamp.fromDate(_cvCollectionDeadline),
          'status': _selectedStatus,
        };

        await widget.internship.update(updatedInternship);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Internship updated successfully!')),
        );

        Navigator.pop(context, widget.internship);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating internship: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Internship'),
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
                maxLines: 3,
                validator: (value) => value == null || value.isEmpty ? 'Description is required' : null,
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
                title: Text('Ending Date: ${_endingDate != null ? DateFormat.yMMMd().format(_endingDate!) : 'Not set'}'),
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
                    });
                  }
                },
              ),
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
                onPressed: _updateInternship,
                child: Text('Update Internship'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
