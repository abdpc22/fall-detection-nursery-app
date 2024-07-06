import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Services/Notification/Notification.dart';
import '../Services/auth/auth_services.dart';
import '../component/Event.dart';
import '../style/AppColors.dart';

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
  late NotificationService notificationService;

  @override
  void initState() {
    super.initState();
    notificationService = NotificationService();
    notificationService.init();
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

  void _scheduleNotification(Event event) {
    DateTime scheduledDate = event.startTime;
    Duration reminderDuration;

    switch (selectedReminder) {
      case '1 min before':
        reminderDuration = const Duration(minutes: 1);
        break;
      case '5 mins before':
        reminderDuration = const Duration(minutes: 5);
        break;
      case '15 mins before':
        reminderDuration = const Duration(minutes: 15);
        break;
      case '30 mins before':
        reminderDuration = const Duration(minutes: 30);
        break;
      default:
        reminderDuration = const Duration(minutes: 1);
    }

    scheduledDate = scheduledDate.subtract(reminderDuration);
    notificationService.scheduleNotification(event.hashCode, event.title, event.description, scheduledDate);
  }

  void _scheduleTestNotification() {
    final DateTime now = DateTime.now();
    final DateTime testTime = now.add(const Duration(seconds: 5));

    notificationService.scheduleNotification(
      testTime.hashCode,
      'Test Notification',
      'This is a test notification',
      testTime,
    );
  }

  void _saveEvent() async {
    if (currentUserRole == 'doctor' && selectedPatient == null) {
      // Show an error message or prompt the user to select a patient
      return;
    }

    final event = Event(
      title: Titlec.text,
      description: Descriptionc.text,
      startTime: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedStartTime.hour,
        _selectedStartTime.minute,
      ),
      endTime: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedEndTime.hour,
        _selectedEndTime.minute,
      ),
    );

    final eventData = {
      'Title': event.title,
      'Description': event.description,
      'Location': Locationc.text,
      'Date': Timestamp.fromDate(event.startTime),
      'startTime': Timestamp.fromDate(event.startTime),
      'endTime': Timestamp.fromDate(event.endTime),
      'Repetition': selectedRepetition,
      'Reminder': selectedReminder,
      'userUid': currentUserRole == 'doctor' ? selectedPatient : auth.currentUser!.uid, // Modify this line
    };

    if (widget.eventRef != null) {
      await widget.eventRef!.update(eventData);
      notificationService.cancelNotification(widget.event!.hashCode);
    } else {
      await firestore.collection('events').add(eventData);
    }

    _scheduleNotification(event);
    Navigator.pop(context);
  }


  void _deleteEvent() async {
    if (widget.eventRef != null) {
      await widget.eventRef!.delete();
      notificationService.cancelNotification(widget.event!.hashCode);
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
              TextField(
                controller: Titlec,
                decoration: const InputDecoration(
                  labelStyle: TextStyle(color: AppColors.bt),
                  labelText: 'Event Name',
                ),
                style: const TextStyle(color: AppColors.wt),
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
              ListTile(
                title: const Text('Event Date', style: TextStyle(color: AppColors.bt)),
                subtitle: Text(
                  DateFormat('yyyy-MM-dd').format(_selectedDate),
                  style: const TextStyle(color: AppColors.wt),
                ),
                trailing: const Icon(Icons.calendar_today, color: AppColors.wt),
                onTap: () => selectDate(context),
              ),
              ListTile(
                title: const Text('Start Time', style: TextStyle(color: AppColors.bt)),
                subtitle: Text(
                  _selectedStartTime.format(context),
                  style: const TextStyle(color: AppColors.wt),
                ),
                trailing: const Icon(Icons.access_time, color: AppColors.wt),
                onTap: () => selectTime(context, true),
              ),
              ListTile(
                title: const Text('End Time', style: TextStyle(color: AppColors.bt)),
                subtitle: Text(
                  _selectedEndTime.format(context),
                  style: const TextStyle(color: AppColors.wt),
                ),
                trailing: const Icon(Icons.access_time, color: AppColors.wt),
                onTap: () => selectTime(context, false),
              ),
              if (currentUserRole == 'doctor')
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16.0),
                    const Text('Select Patient', style: TextStyle(color: AppColors.bt)),
                    DropdownButton<String>(
                      value: selectedPatient,
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedPatient = newValue;
                        });
                      },
                      items: supervisedPatients.map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value, style: const TextStyle(color: AppColors.wt)),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      const Text('Repetition', style: TextStyle(color: AppColors.bt)),
                      DropdownButton<String>(
                        value: selectedRepetition,
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedRepetition = newValue!;
                          });
                        },
                        items: <String>['One Time Event', 'Daily', 'Weekly', 'Monthly']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value, style: const TextStyle(color: AppColors.wt)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('Reminder', style: TextStyle(color: AppColors.bt)),
                      DropdownButton<String>(
                        value: selectedReminder,
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedReminder = newValue!;
                          });
                        },
                        items: <String>['1 min before', '5 mins before', '15 mins before', '30 mins before']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value, style: const TextStyle(color: AppColors.wt)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 32.0),
              Center(
                child: ElevatedButton(
                  onPressed: _saveEvent,
                  child: const Text('Save Event', style: TextStyle(color: AppColors.wt)),
                ),
              ),
              const SizedBox(height: 32.0),
              Center(
                child: ElevatedButton(
                  onPressed: _scheduleTestNotification,
                  child: const Text('Test Notification', style: TextStyle(color: AppColors.wt)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
