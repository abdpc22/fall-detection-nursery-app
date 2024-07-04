import 'package:flutter/material.dart';
import 'package:senior/style/AppColors.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'AddEventPage.dart';
import 'package:senior/component/Event.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime focusedDay = DateTime.now();
  DateTime firstDay = DateTime(DateTime.now().year);
  DateTime lastDay = DateTime(DateTime.now().year + 5);
  Map<DateTime, List<Event>> events = {};

  @override
  void initState() {
    super.initState();
    initlizeNotifications();
    _loadEventsForMonth(focusedDay);

  }



  void initlizeNotifications(){
    flutterLocalNotificationsPlugin = new FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    flutterLocalNotificationsPlugin.initialize(initializationSettings, onDidReceiveNotificationResponse: (details) async {
      ///TODO:
    },);
    flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification tapped logic here
        if (response.payload != null) {
          // Handle your payload here
        }
      },
    );

  }

  List<Event> getEventsForDay(DateTime day) {
    return events[day] ?? [];
  }

  void _loadEventsForMonth(DateTime day) {
    DateTime monthStart = DateTime(day.year, day.month, 1);
    DateTime monthEnd = DateTime(day.year, day.month + 1, 0);

    firestore
        .collection('events')
        .where('Date', isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart))
        .where('Date', isLessThanOrEqualTo: Timestamp.fromDate(monthEnd))
        .get()
        .then((snapshot) {
      Map<DateTime, List<Event>> newEvents = {};
      for (var doc in snapshot.docs) {
        Event event = Event(
          title: doc.get('Title') ?? 'No Title',
          description: doc.get('Description') ?? 'No Description',
          startTime: (doc.get('startTime') as Timestamp).toDate(),
          endTime: (doc.get('endTime') as Timestamp).toDate(),
        );
        DateTime eventDay = DateTime(event.startTime.year, event.startTime.month, event.startTime.day);
        if (newEvents[eventDay] == null) {
          newEvents[eventDay] = [];
        }
        newEvents[eventDay]!.add(event);
      }
      setState(() {
        events = newEvents;
      });
    });
  }


  void _scheduleNotification(Event event, String reminder) {
    DateTime scheduledNotificationDateTime;

    switch (reminder) {
      case '1 min before':
        scheduledNotificationDateTime = event.startTime.subtract(Duration(minutes: 1));
        break;
      case '30 min before':
        scheduledNotificationDateTime = event.startTime.subtract(Duration(minutes: 30));
        break;
      case '1 hour before':
        scheduledNotificationDateTime = event.startTime.subtract(Duration(hours: 1));
        break;
      case '1 day before':
        scheduledNotificationDateTime = event.startTime.subtract(Duration(days: 1));
        break;
      default:
        scheduledNotificationDateTime = event.startTime;
    }

    var androidPlatformChannelSpecifics = const AndroidNotificationDetails(
      'your channel id',
      'your channel name',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    
  }



  void _selectedDay(DateTime day, DateTime focusedDay) {
    setState(() {
      this.focusedDay = day;
    });
  }

  void _editEvent(Event event, DocumentReference eventRef) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEventPage(event: event, eventRef: eventRef),
      ),
    );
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
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AddEventPage(),
          ),
        ),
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
              onPageChanged: _loadEventsForMonth,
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
              height: 200,
              child: ListView.builder(
                itemCount: getEventsForDay(focusedDay).length,
                itemBuilder: (context, index) {
                  final event = getEventsForDay(focusedDay)[index];
                  return ListTile(
                    title: Text(event.title, style: const TextStyle(color: AppColors.wt, fontSize: 20)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(event.description, style: const TextStyle(color: AppColors.wt)),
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
                        firestore
                            .collection('events')
                            .where('Title', isEqualTo: event.title)
                            .where('Description', isEqualTo: event.description)
                            .where('startTime', isEqualTo: Timestamp.fromDate(event.startTime))
                            .where('endTime', isEqualTo: Timestamp.fromDate(event.endTime))
                            .get()
                            .then((snapshot) {
                          if (snapshot.docs.isNotEmpty) {
                            _editEvent(event, snapshot.docs.first.reference);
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
