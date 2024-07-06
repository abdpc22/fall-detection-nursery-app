import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:senior/style/AppColors.dart';
import '../Services/auth/auth_services.dart';
import 'AddEventPage.dart';
import 'package:senior/component/Event.dart';
// Import AuthService

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime focusedDay = DateTime.now();
  DateTime firstDay = DateTime(DateTime.now().year);
  DateTime lastDay = DateTime(DateTime.now().year + 5);
  Map<DateTime, List<Event>> events = {};

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    AuthService authService = Provider.of<AuthService>(context, listen: false);
    User? currentUser = authService.currentUser;
    if (currentUser == null) return;

    String role = await authService.getCurrentUserRole() ?? 'patient';
    List<String> assignedDoctors = [];

    if (role == 'caretaker') {
      assignedDoctors = await authService.getSupervisedPatients(currentUser.uid) ?? [];
    } else {
      assignedDoctors = [currentUser.uid];
    }

    Map<DateTime, List<Event>> newEvents = await authService.getEventsForUsers(assignedDoctors);

    setState(() {
      events = newEvents;
    });
  }

  // Get the events for each selected day
  List<Event> getEventsForDay(DateTime day) {
    return events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  // This is so that the focused day becomes the one the user presses
  void _selectedDay(DateTime day, DateTime focusedDay) {
    setState(() {
      this.focusedDay = day;
    });

    _loadEventsForDay(day);
  }

  Future<void> _loadEventsForDay(DateTime day) async {
    AuthService authService = Provider.of<AuthService>(context, listen: false);
    User? currentUser = authService.currentUser;
    if (currentUser == null) return;

    String role = await authService.getCurrentUserRole() ?? 'patient';
    List<String> assignedDoctors = [];

    if (role == 'caretaker') {
      assignedDoctors = await authService.getSupervisedPatients(currentUser.uid) ?? [];
    } else {
      assignedDoctors = [currentUser.uid];
    }

    Timestamp dayStart = Timestamp.fromDate(DateTime(day.year, day.month, day.day));
    Timestamp dayEnd = Timestamp.fromDate(DateTime(day.year, day.month, day.day, 23, 59, 59));

    Map<DateTime, List<Event>> newEvents = await authService.getEventsForDay(dayStart, dayEnd, assignedDoctors);

    setState(() {
      events[day] = newEvents[day] ?? [];
    });
  }

  void _editEvent(Event event, DocumentReference eventRef) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEventPage(event: event, eventRef: eventRef),
      ),
    ).then((_) {
      _loadEvents(); // Reload events when returning from AddEventPage
    });
  }

  void _navigateToAddEventPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEventPage(),
      ),
    ).then((_) {
      _loadEvents(); // Reload events when returning from AddEventPage
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar', style: TextStyle(letterSpacing: 1)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 20,
        onPressed: _navigateToAddEventPage,
        backgroundColor: AppColors.bt,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            TableCalendar(
              selectedDayPredicate: (day) => isSameDay(day, focusedDay),
              focusedDay: focusedDay,
              firstDay: firstDay,
              lastDay: lastDay,
              onDaySelected: _selectedDay,
              startingDayOfWeek: StartingDayOfWeek.saturday,
              availableGestures: AvailableGestures.all,
              daysOfWeekStyle: const DaysOfWeekStyle(
                weekendStyle: TextStyle(
                  color: AppColors.txt,
                ),
                weekdayStyle: TextStyle(
                  color: AppColors.bt,
                ),
              ),
              headerStyle: HeaderStyle(
                formatButtonShowsNext: false,
                formatButtonTextStyle: const TextStyle(color: AppColors.bt),
                formatButtonDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.bt),
                ),
                titleTextStyle: const TextStyle(color: AppColors.bt),
                rightChevronIcon: const Icon(
                  Icons.arrow_forward_ios_outlined,
                  color: AppColors.bt,
                  size: 12,
                ),
                leftChevronIcon: const Icon(
                  Icons.arrow_back_ios_outlined,
                  color: AppColors.bt,
                  size: 12,
                ),
                headerMargin: const EdgeInsets.symmetric(horizontal: 40),
                titleCentered: true,
              ),
              calendarStyle: const CalendarStyle(
                weekendTextStyle: TextStyle(color: AppColors.txt),
                defaultTextStyle: TextStyle(color: AppColors.bt),
              ),
              calendarFormat: _calendarFormat,
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
            ),
            const Divider(color: AppColors.primary, thickness: 1),
            SizedBox(
              width: double.infinity,
              height: 230,
              child: ListView.builder(
                itemCount: getEventsForDay(focusedDay).length,
                itemBuilder: (context, index) {
                  final event = getEventsForDay(focusedDay)[index];
                  return ListTile(
                    title: Text(event.title, style: const TextStyle(color: AppColors.wt, fontSize: 20)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Description: ${event.description}", style: const TextStyle(color: AppColors.wt)),
                        const SizedBox(height: 4),
                        Text(
                          'Start Time: ${event.startTime.hour}:${event.startTime.minute.toString().padLeft(2, '0')} ${event.startTime.hour < 12 ? 'AM' : 'PM'}',
                          style: const TextStyle(color: AppColors.wt),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'End Time: ${event.endTime.hour}:${event.endTime.minute.toString().padLeft(2, '0')} ${event.endTime.hour < 12 ? 'AM' : 'PM'}',
                          style: const TextStyle(color: AppColors.wt),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.wt),
                      onPressed: () {
                        Provider.of<AuthService>(context, listen: false)
                            .findEventByDetails(event)
                            .then((eventRef) {
                          if (eventRef != null) {
                            _editEvent(event, eventRef);
                          }
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
