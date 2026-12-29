import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../Services/auth/auth_services.dart';
import '../Services/event/event_service.dart';
import '../component/Event.dart';
import '../style/AppColors.dart';
import '../utils/helpers.dart';
import 'AddEventPage.dart';

/// Month calendar with the events of one day listed underneath.
///
///  - [patientIds] == null: the signed-in patient's own calendar
///  - otherwise:            the calendar(s) of those patients (caretaker view)
///
/// Only the visible month (plus the spill-over days) is loaded, and it is
/// loaded again only when the user changes month or edits an event.
class CalendarPage extends StatefulWidget {
  final List<String>? patientIds;

  /// uid -> name, shown on each event when several patients share the calendar.
  final Map<String, String> patientNames;

  const CalendarPage({super.key, this.patientIds, this.patientNames = const {}});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late final EventService _service = context.read<EventService>();
  late final List<String> _patientIds =
      widget.patientIds ?? [context.read<AuthService>().currentUser!.uid];

  CalendarFormat _format = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  Map<DateTime, List<Event>> _eventsByDay = {};
  bool _loading = false;

  /// New events can only be added when it is clear whose calendar it is.
  String? get _addTarget => _patientIds.length == 1 ? _patientIds.first : null;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  DateTime _dayKey(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Loads the focused month, plus a week either side because the grid also
  /// shows a few days of the neighbouring months.
  Future<void> _loadEvents() async {
    setState(() => _loading = true);
    try {
      final from = DateTime(_focusedDay.year, _focusedDay.month, 1).subtract(const Duration(days: 7));
      final to = DateTime(_focusedDay.year, _focusedDay.month + 1, 1).add(const Duration(days: 7));
      final events = await _service.getEvents(patientIds: _patientIds, from: from, to: to);

      final grouped = <DateTime, List<Event>>{};
      for (final e in events) {
        grouped.putIfAbsent(_dayKey(e.startTime), () => []).add(e);
      }
      if (mounted) setState(() => _eventsByDay = grouped);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not load events: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Event> _eventsFor(DateTime day) => _eventsByDay[_dayKey(day)] ?? [];

  Future<void> _openEditor({Event? event}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEventPage(event: event, patientId: _addTarget),
      ),
    );
    if (changed == true) _loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _eventsFor(_selectedDay);
    final timeFormat = DateFormat('h:mm a');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar', style: TextStyle(letterSpacing: 1)),
        centerTitle: true,
        actions: [
          // events are loaded once per month, so offer a manual reload
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _loadEvents,
          ),
        ],
      ),
      floatingActionButton: _addTarget == null
          ? null
          : FloatingActionButton(
              elevation: 20,
              onPressed: _openEditor,
              backgroundColor: AppColors.bt,
              child: const Icon(Icons.add, color: Colors.black),
            ),
      body: Column(
        children: [
          _buildCalendar(),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          const Divider(color: AppColors.primary, thickness: 1),
          Expanded(
            child: selectedEvents.isEmpty
                ? const Center(child: Text('No events on this day'))
                : ListView.builder(
                    itemCount: selectedEvents.length,
                    itemBuilder: (context, i) => _buildEventTile(selectedEvents[i], timeFormat),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventTile(Event event, DateFormat timeFormat) {
    const style = TextStyle(color: AppColors.wt);
    final patientName = widget.patientNames[event.patientId];
    return ListTile(
      title: Text(event.title, style: const TextStyle(color: AppColors.wt, fontSize: 20)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_patientIds.length > 1 && patientName != null)
            Text('Patient: $patientName', style: style),
          if (event.description.isNotEmpty) Text('Description: ${event.description}', style: style),
          if (event.location.isNotEmpty) Text('Location: ${event.location}', style: style),
          const SizedBox(height: 4),
          Text('Start Time: ${timeFormat.format(event.startTime)}', style: style),
          Text('End Time: ${timeFormat.format(event.endTime)}', style: style),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.edit, color: AppColors.wt),
        onPressed: () => _openEditor(event: event),
      ),
    );
  }

  Widget _buildCalendar() {
    return TableCalendar<Event>(
      selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
      focusedDay: _focusedDay,
      firstDay: DateTime(DateTime.now().year),
      lastDay: DateTime(DateTime.now().year + 5),
      eventLoader: _eventsFor, // the little dots under days that have events
      onDaySelected: (selected, focused) => setState(() {
        _selectedDay = selected;
        _focusedDay = focused;
      }),
      onPageChanged: (focused) {
        _focusedDay = focused;
        _loadEvents();
      },
      startingDayOfWeek: StartingDayOfWeek.saturday,
      availableGestures: AvailableGestures.all,
      calendarFormat: _format,
      onFormatChanged: (format) => setState(() => _format = format),
      daysOfWeekStyle: const DaysOfWeekStyle(
        weekendStyle: TextStyle(color: AppColors.txt),
        weekdayStyle: TextStyle(color: AppColors.bt),
      ),
      headerStyle: HeaderStyle(
        formatButtonShowsNext: false,
        formatButtonTextStyle: const TextStyle(color: AppColors.bt),
        formatButtonDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.bt),
        ),
        titleTextStyle: const TextStyle(color: AppColors.bt),
        rightChevronIcon: const Icon(Icons.arrow_forward_ios_outlined, color: AppColors.bt, size: 12),
        leftChevronIcon: const Icon(Icons.arrow_back_ios_outlined, color: AppColors.bt, size: 12),
        headerMargin: const EdgeInsets.symmetric(horizontal: 40),
        titleCentered: true,
      ),
      calendarStyle: const CalendarStyle(
        weekendTextStyle: TextStyle(color: AppColors.txt),
        defaultTextStyle: TextStyle(color: AppColors.bt),
      ),
    );
  }
}
