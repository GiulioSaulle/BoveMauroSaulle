import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:location_picker_text_field/open_street_location_picker.dart';
import '../../../models/internship.dart';

class EditInternshipPage extends StatefulWidget {
  final Internship internship;

  const EditInternshipPage({super.key, required this.internship});

  @override
  State<EditInternshipPage> createState() => _EditInternshipPageState();
}

class _EditInternshipPageState extends State<EditInternshipPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _applicationDomainController;
  late TextEditingController _taskController;
  late TextEditingController _locationController;
  late List<String> _tasks;
  late String _selectedStatus;
  late DateTime _startingDate;
  late DateTime? _endingDate;
  late DateTime _cvCollectionDeadline;
  late bool _isPaid;
  late double _paymentAmount;
  late bool _providesMentorship;
  late bool _providesTraining;
  late bool _healthInsurance;
  late bool _transportationAllowance;
  late bool _remoteWorkOption;
  late bool _gymMembership;
  late List<String> _otherBenefits;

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

    _isPaid = widget.internship.terms?['isPaid'] ?? false;
    _paymentAmount = (widget.internship.terms?['paymentAmount']?.toDouble()) ?? 0.0;
    _providesMentorship = widget.internship.terms?['providesMentorship'] ?? false;
    _providesTraining = widget.internship.terms?['providesTraining'] ?? false;

    _healthInsurance = widget.internship.benefits?['healthInsurance'] ?? false;
    _transportationAllowance = widget.internship.benefits?['transportationAllowance'] ?? false;
    _remoteWorkOption = widget.internship.benefits?['remoteWorkOption'] ?? false;
    _gymMembership = widget.internship.benefits?['gymMembership'] ?? false;
    _otherBenefits = List<String>.from(widget.internship.benefits?['others'] ?? []);
    _locationController = TextEditingController(text:widget.internship.location);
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
          'terms': {
            'isPaid': _isPaid,
            'paymentAmount': _paymentAmount,
            'providesMentorship': _providesMentorship,
            'providesTraining': _providesTraining,
          },
          'benefits': {
            'healthInsurance': _healthInsurance,
            'transportationAllowance': _transportationAllowance,
            'remoteWorkOption': _remoteWorkOption,
            'gymMembership': _gymMembership,
            'others': _otherBenefits,
          },
          'location':_locationController.text.trim(),
        };

        await widget.internship.update(updatedInternship);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Internship updated successfully!')),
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
        title: const Text('Edit Internship'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value == null || value.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (value) => value == null || value.isEmpty ? 'Description is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _applicationDomainController,
                decoration: const InputDecoration(labelText: 'Application Domain'),
                validator: (value) => value == null || value.isEmpty ? 'Application domain is required' : null,
              ),
              const SizedBox(height: 16),
              const Text('Tasks:', style: TextStyle(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _tasks
                    .map(
                      (task) => Chip(
                    label: Text(task),
                    deleteIcon: const Icon(Icons.close),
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
                      decoration: const InputDecoration(hintText: 'Add task'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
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
              const SizedBox(height: 16),
              ListTile(
                title: Text('Starting Date: ${DateFormat.yMMMd().format(_startingDate)}'),
                trailing: const Icon(Icons.calendar_today),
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
              const SizedBox(height: 16),
              ListTile(
                title: Text('Ending Date: ${_endingDate != null ? DateFormat.yMMMd().format(_endingDate!) : 'Not set'}'),
                trailing: const Icon(Icons.calendar_today),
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
                trailing: const Icon(Icons.calendar_today),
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
              //is paid
              CheckboxListTile(
                title: const Text('Is Paid'),
                value: _isPaid,
                onChanged: (value) => setState(() => _isPaid = value!),
              ),
              //payment amount
              if(_isPaid)
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Payment Amount'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => _paymentAmount = double.tryParse(value) ?? 0.0,
                ),
              //provide mentorship
              CheckboxListTile(
                title: const Text('Provides Mentorship'),
                value: _providesMentorship,
                onChanged: (value) => setState(() => _providesMentorship = value!),
              ),
              //provides training
              CheckboxListTile(
                title: const Text('Provides Training'),
                value: _providesTraining,
                onChanged: (value) => setState(() => _providesTraining = value!),
              ),
              //health insurance
              CheckboxListTile(
                title: const Text('Health Insurance'),
                value: _healthInsurance,
                onChanged: (value) => setState(() => _healthInsurance = value!),
              ),
              //transport allowance
              CheckboxListTile(
                title: const Text('Transportation Allowance'),
                value: _transportationAllowance,
                onChanged: (value) => setState(() => _transportationAllowance = value!),
              ),
              //remote work
              CheckboxListTile(
                title: const Text('Remote Work Option'),
                value: _remoteWorkOption,
                onChanged: (value) => setState(() => _remoteWorkOption = value!),
              ),
              //gym membership
              CheckboxListTile(
                title: const Text('Gym Membership'),
                value: _gymMembership,
                onChanged: (value) => setState(() => _gymMembership = value!),
              ),
              //others
              TextFormField(
                decoration: const InputDecoration(labelText: 'Other Benefits (comma separated)'),
                onChanged: (value) => _otherBenefits
                  ..clear()
                  ..addAll(value.split(',').map((e) => e.trim())),
              ),
              const SizedBox(height: 16),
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
                decoration: const InputDecoration(labelText: 'Status'),
              ),

              const SizedBox(height: 16),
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
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _updateInternship,
                child: const Text('Update Internship'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
