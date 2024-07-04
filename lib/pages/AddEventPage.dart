import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:senior/style/AppColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Services/auth/auth_services.dart';
import '../component/Event.dart';

class AddEventPage extends StatefulWidget {
  final String? patientUid;
  final Event? event;
  final DocumentReference? eventRef;

  const AddEventPage({super.key, this.patientUid, this.event, this.eventRef});

  @override
  _AddEventPageState createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;
  final TextEditingController Titlec = TextEditingController();
  final TextEditingController Locationc = TextEditingController();
  final TextEditingController Descriptionc = TextEditingController();
  String selectedRepetition = 'One Time Event';
  String selectedReminder = '1 min before';

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedStartTime = TimeOfDay.now();
  TimeOfDay _selectedEndTime = TimeOfDay.now();

  String? currentUserRole;
  String? selectedPatient;
  List<String> supervisedPatients = [];

  @override
  void initState() {
    super.initState();
    if (widget.event != null) {
      Titlec.text = widget.event!.title;
      Descriptionc.text = widget.event!.description;
      _selectedDate = widget.event!.startTime;
      _selectedStartTime = TimeOfDay.fromDateTime(widget.event!.startTime);
      _selectedEndTime = TimeOfDay.fromDateTime(widget.event!.endTime);
    }
    _initializeUserRole();
  }

  Future<void> _initializeUserRole() async {
    final authService = AuthService();
    String? role = await authService.getCurrentUserRole();
    setState(() {
      currentUserRole = role;
    });

    if (role == 'doctor') {
      List<String>? patients = await authService.getSupervisedPatients(auth.currentUser!.uid);
      setState(() {
        supervisedPatients = patients ?? [];
        if (widget.patientUid != null) {
          selectedPatient = widget.patientUid;
        }
      });
    } else if (role == 'patient') {
      setState(() {
        selectedPatient = auth.currentUser!.uid;
      });
    }
  }

  @override
  void dispose() {
    Titlec.dispose();
    Locationc.dispose();
    Descriptionc.dispose();
    super.dispose();
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 5),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _selectedStartTime : _selectedEndTime,
    );
    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _selectedStartTime = picked;
        } else {
          _selectedEndTime = picked;
        }
      });
    }
  }

  void _saveEvent() async {
    if (currentUserRole == 'doctor' && selectedPatient == null) {

      return;
    }
    final event = {
      'Title': Titlec.text,
      'Description': Descriptionc.text,
      'Location': Locationc.text,
      'Date': Timestamp.fromDate(DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      )),
      'startTime': Timestamp.fromDate(DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedStartTime.hour,
        _selectedStartTime.minute,
      )),
      'endTime': Timestamp.fromDate(DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedEndTime.hour,
        _selectedEndTime.minute,
      )),
      'Repetition': selectedRepetition,
      'Reminder': selectedReminder,
      'userUid': currentUserRole == 'doctor' ? selectedPatient : auth.currentUser!.uid,
    };

    if (widget.eventRef != null) {
      await widget.eventRef!.update(event);
    } else {
      await firestore.collection('events').add(event);
    }
    Navigator.pop(context);
  }

  void _deleteEvent() async {
    if (widget.eventRef != null) {
      await widget.eventRef!.delete();
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event == null ? 'Add Event' : 'Edit Event'),
        actions: widget.event == null
            ? []
            : [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteEvent,
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: Titlec,
                decoration: const InputDecoration(
                  labelStyle: TextStyle(color: AppColors.bt),
                  labelText: 'Event Name',
                ),
                style: const TextStyle(color: AppColors.wt),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextField(
                controller: Descriptionc,
                decoration: const InputDecoration(
                  labelStyle: TextStyle(color: AppColors.bt),
                  labelText: 'Description',
                ),
                style: const TextStyle(color: AppColors.wt),

              ),
              const SizedBox(height: 16.0),
              TextField(
                controller: Locationc,
                decoration: const InputDecoration(
                  labelStyle: TextStyle(color: AppColors.bt),
                  labelText: 'Location',
                ),
                style: const TextStyle(color: AppColors.wt),
              ),
              const SizedBox(height: 16.0),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => selectDate(context),
                    child: Text(
                      DateFormat('E, yyyy-MM-dd').format(_selectedDate),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () => selectTime(context, true),
                        child: Text(
                          'Start Time: ${_selectedStartTime.format(context)}',
                        ),
                      ),
                      TextButton(
                        onPressed: () => selectTime(context, false),
                        child: Text(
                          'End Time: ${_selectedEndTime.format(context)}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (currentUserRole == 'doctor') ...[
                const SizedBox(height: 16.0),

              ],
              const SizedBox(height: 16.0),
              Row(
                children: [
                  const Text('Repeat: '),
                  DropdownButton<String>(
                    dropdownColor: AppColors.dark,
                    style: const TextStyle(color: AppColors.wt),
                    value: selectedRepetition,
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedRepetition = newValue!;
                      });
                    },
                    items: <String>['One Time Event', 'Daily', 'Weekly', 'Monthly', 'Yearly']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('Reminder: '),
                  DropdownButton<String>(
                    dropdownColor: AppColors.dark,
                    style: const TextStyle(color: AppColors.wt),
                    value: selectedReminder,
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedReminder = newValue!;
                      });
                    },
                    items: <String>['1 min before', '5 mins before', '30 mins before', '1 hour before','1 day before']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              Center(
                child: ElevatedButton(
                  onPressed: _saveEvent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.bt,
                  ),
                  child: Text(widget.event == null ? 'Create Event' : 'Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
