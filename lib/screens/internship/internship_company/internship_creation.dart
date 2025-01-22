import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:location_picker_text_field/open_street_location_picker.dart';
import '../../../decorators/drawers/company_drawer.dart';
import '../../../models/internship.dart';
import '../../../models/company.dart';
import '../../home/company_homepage.dart';

//this page is used for internship creation by the company
class CreateInternshipPage extends StatefulWidget {
  final Company company;

  const CreateInternshipPage({super.key, required this.company});

  @override
  State<CreateInternshipPage> createState() => _CreateInternshipPageState();
}

class _CreateInternshipPageState extends State<CreateInternshipPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _applicationDomainController =
      TextEditingController();
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final List<String> _tasks = [];
  String _selectedStatus = Internship.statuses.first;
  DateTime _startingDate = DateTime.now();
  DateTime? _endingDate;
  int? _monthsToAdd;
  DateTime _cvCollectionDeadline = DateTime.now();
  bool _isPaid = false;
  double _paymentAmount = 0.0;
  bool _providesMentorship = false;
  bool _providesTraining = false;
  bool _healthInsurance = false;
  bool _transportationAllowance = false;
  bool _remoteWorkOption = false;
  bool _gymMembership = false;
  final List<String> _otherBenefits = [];

  Future<void> _submitInternship() async {
    //check on given date
    if (_cvCollectionDeadline.isAfter(_startingDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('CV Collection Deadline cannot be after the Starting Date!'),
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
            ? DateTime(_startingDate.year, _startingDate.month + _monthsToAdd!,
                _startingDate.day)
            : _endingDate;

        //use company location if the company don't specify it
        final _location = _locationController.text.trim().isNotEmpty
            ? _locationController.text.trim()
            : (widget.company.location ?? '');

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
          terms: {
            'isPaid': _isPaid,
            'paymentAmount': _paymentAmount,
            'providesMentorship': _providesMentorship,
            'providesTraining': _providesTraining,
          },
          benefits: {
            'healthInsurance': _healthInsurance,
            'transportationAllowance': _transportationAllowance,
            'remoteWorkOption': _remoteWorkOption,
            'gymMembership': _gymMembership,
            'others': _otherBenefits,
          },
          location: _location,
        );

        await internship.createInternship(widget.company.uid);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Internship created successfully!')),
        );

        Navigator.pop(context);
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
        title: const Text('Create Internship'),
      ),
      drawer: customDrawer(context, widget.company),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Description is required'
                    : null,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _applicationDomainController,
                decoration:
                    const InputDecoration(labelText: 'Application Domain'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Application domain is required'
                    : null,
              ),
              const SizedBox(height: 16),

              const Text('Tasks:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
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
                title: Text(
                    'Starting Date: ${DateFormat.yMMMd().format(_startingDate)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? date = await showDatePicker(
                    context: context,
                    initialDate: _startingDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                    builder: (BuildContext context, Widget? child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          dialogBackgroundColor: Colors.blueGrey[50], // Custom background color
                          colorScheme: ColorScheme.light(
                            primary: Colors.teal, // Header background color
                            onPrimary: Colors.white, // Header text color
                            onSurface: Colors.black, // Body text color
                          ),
                        ),
                        child: child!,
                      );
                    },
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
                title: Text(_monthsToAdd != null
                    ? 'Ending Date: ${DateFormat.yMMMd().format(DateTime(_startingDate.year, _startingDate.month + _monthsToAdd!, _startingDate.day))} (by adding months)'
                    : 'Ending Date: ${_endingDate != null ? DateFormat.yMMMd().format(_endingDate!) : 'Not set'}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? date = await showDatePicker(
                    context: context,
                    initialDate: _startingDate,
                    firstDate: _startingDate,
                    lastDate: DateTime(2100),
                    builder: (BuildContext context, Widget? child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          dialogBackgroundColor: Colors.blueGrey[50], // Custom background color
                          colorScheme: ColorScheme.light(
                            primary: Colors.teal, // Header background color
                            onPrimary: Colors.white, // Header text color
                            onSurface: Colors.black, // Body text color
                          ),
                        ),
                        child: child!,
                      );
                    },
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
                decoration: const InputDecoration(
                    labelText: 'Or add months to starting date'),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    _monthsToAdd = int.tryParse(value);
                    _endingDate = null;
                  });
                },

              ),
              const SizedBox(height: 16),

              ListTile(
                title: Text(
                    'CV Collection Deadline: ${DateFormat.yMMMd().format(_cvCollectionDeadline)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? date = await showDatePicker(
                    context: context,
                    initialDate: _cvCollectionDeadline,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                    builder: (BuildContext context, Widget? child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          dialogBackgroundColor: Colors.blueGrey[50], // Custom background color
                          colorScheme: ColorScheme.light(
                            primary: Colors.teal, // Header background color
                            onPrimary: Colors.white, // Header text color
                            onSurface: Colors.black, // Body text color
                          ),
                        ),
                        child: child!,
                      );
                    },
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
              if (_isPaid)
                TextFormField(
                  key: Key('amount'),
                  decoration:
                      const InputDecoration(labelText: 'Payment Amount'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) =>
                      _paymentAmount = double.tryParse(value) ?? 0.0,
                ),
              //provide mentorship
              CheckboxListTile(
                title: const Text('Provides Mentorship'),
                value: _providesMentorship,
                onChanged: (value) =>
                    setState(() => _providesMentorship = value!),
              ),
              //provides training
              CheckboxListTile(
                title: const Text('Provides Training'),
                value: _providesTraining,
                onChanged: (value) =>
                    setState(() => _providesTraining = value!),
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
                onChanged: (value) =>
                    setState(() => _transportationAllowance = value!),
              ),
              //remote work
              CheckboxListTile(
                title: const Text('Remote Work Option'),
                value: _remoteWorkOption,
                onChanged: (value) =>
                    setState(() => _remoteWorkOption = value!),
              ),
              //gym membership
              CheckboxListTile(
                title: const Text('Gym Membership'),
                value: _gymMembership,
                onChanged: (value) => setState(() => _gymMembership = value!),
              ),
              //others
              TextFormField(
                decoration: const InputDecoration(
                    labelText: 'Other Benefits (comma separated)'),
                onChanged: (value) => _otherBenefits
                  ..clear()
                  ..addAll(value.split(',').map((e) => e.trim())),
              ),
              const SizedBox(height: 16),

              //TODO comment this
              //DEBUG PURPOSE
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
              SizedBox(height: 32),

              ElevatedButton(
                onPressed: _submitInternship,
                child: const Text('Create Internship'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
