import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../Services/auth/auth_services.dart';
import '../Services/event/event_service.dart';
import '../component/Event.dart';
import '../style/AppColors.dart';
import '../utils/helpers.dart';

/// Create a new event, or edit/delete an existing one.
///
///  - [event] set          -> edit mode (repeat can't change, delete button shown)
///  - [patientId] set      -> the event goes on that patient's calendar
///  - neither              -> it goes on the signed-in user's own calendar
///
/// Pops with `true` when something was saved/deleted so the caller reloads.
class AddEventPage extends StatefulWidget {
  final String? patientId;
  final Event? event;

  const AddEventPage({super.key, this.patientId, this.event});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  static const _reminderOptions = [1, 5, 15, 30];

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();

  late DateTime _date;
  late TimeOfDay _start;
  late TimeOfDay _end;
  Repeat _repeat = Repeat.none;
  int _reminderMinutes = 1;
  bool _saving = false;

  Event? get _editing => widget.event;

  @override
  void initState() {
    super.initState();
    final e = _editing;
    _date = e?.startTime ?? DateTime.now();
    _start = TimeOfDay.fromDateTime(e?.startTime ?? DateTime.now());
    _end = TimeOfDay.fromDateTime(e?.endTime ?? DateTime.now());
    if (e != null) {
      _title.text = e.title;
      _description.text = e.description;
      _location.text = e.location;
      _repeat = e.repeat;
      _reminderMinutes = e.reminderMinutes;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  DateTime _combine(DateTime date, TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      // allow the event's own (possibly past) date when editing
      firstDate: _date.isBefore(now) ? _date : now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  Future<void> _save() async {
    final start = _combine(_date, _start);
    final end = _combine(_date, _end);
    final title = _title.text.trim();
    final description = _description.text.trim();
    final location = _location.text.trim();
    if (title.isEmpty) return showSnack(context, 'Please enter an event name');
    if (!end.isAfter(start)) return showSnack(context, 'End time must be after start time');

    setState(() => _saving = true);
    try {
      final service = context.read<EventService>();
      final me = context.read<AuthService>().currentUser!.uid;
      final existing = _editing;

      if (existing != null) {
        await service.updateEvent(existing.copyWith(
          title: title,
          description: description,
          location: location,
          startTime: start,
          endTime: end,
          reminderMinutes: _reminderMinutes,
        ));
      } else {
        await service.createEvent(Event(
          title: title,
          description: description,
          location: location,
          startTime: start,
          endTime: end,
          patientId: widget.patientId ?? me,
          createdBy: me,
          repeat: _repeat,
          reminderMinutes: _reminderMinutes,
        ));
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Could not save the event: $e');
      }
    }
  }

  Future<void> _delete() async {
    final event = _editing!;
    final inSeries = event.seriesId != null;

    // null = dialog dismissed, false = only this one, true = this and following
    final includeFollowing = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        contentTextStyle: const TextStyle(color: AppColors.dark),
        title: const Text('Delete Event'),
        content: Text(inSeries
            ? 'Do you want to delete just this event or all future ones?'
            : 'Delete this event?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(inSeries ? 'Just this event' : 'Delete'),
          ),
          if (inSeries)
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('All future events'),
            ),
        ],
      ),
    );
    if (includeFollowing == null || !mounted) return;

    setState(() => _saving = true);
    try {
      await context.read<EventService>().deleteEvent(event, includeFollowing: includeFollowing);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Could not delete the event: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'Add Event'),
        actions: [
          if (isEditing)
            IconButton(icon: const Icon(Icons.delete), onPressed: _saving ? null : _delete),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _textField(_title, 'Event Name'),
            const SizedBox(height: 16),
            _textField(_description, 'Description'),
            const SizedBox(height: 16),
            _textField(_location, 'Location'),
            const SizedBox(height: 16),
            _pickerTile(
              title: 'Event Date',
              value: DateFormat('E, yyyy-MM-dd').format(_date),
              icon: Icons.calendar_today,
              onTap: _pickDate,
            ),
            _pickerTile(
              title: 'Start Time',
              value: _start.format(context),
              icon: Icons.access_time_sharp,
              onTap: () => _pickTime(isStart: true),
            ),
            _pickerTile(
              title: 'End Time',
              value: _end.format(context),
              icon: Icons.access_time_sharp,
              onTap: () => _pickTime(isStart: false),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // a series can't change how it repeats after it was created
                if (!isEditing)
                  _dropdown<Repeat>(
                    label: 'Repeat: ',
                    value: _repeat,
                    options: Repeat.values,
                    text: (r) => r.label,
                    onChanged: (r) => setState(() => _repeat = r),
                  ),
                _dropdown<int>(
                  label: 'Reminder: ',
                  value: _reminderMinutes,
                  options: _reminderOptions,
                  text: (m) => m == 1 ? '1 min before' : '$m mins before',
                  onChanged: (m) => setState(() => _reminderMinutes = m),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Center(
              child: _saving
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      child: Text(
                        isEditing ? 'Save Changes' : 'Create Event',
                        style: const TextStyle(color: AppColors.bt),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField(TextEditingController controller, String label) => TextField(
        controller: controller,
        style: const TextStyle(color: AppColors.wt),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.bt),
        ),
      );

  Widget _pickerTile({
    required String title,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) =>
      ListTile(
        onTap: onTap,
        title: Text(title, style: const TextStyle(color: AppColors.bt)),
        subtitle: Text(value, style: const TextStyle(color: AppColors.wt)),
        trailing: Icon(icon, color: AppColors.wt),
      );

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> options,
    required String Function(T) text,
    required ValueChanged<T> onChanged,
  }) =>
      Column(
        children: [
          Text(label, style: const TextStyle(color: AppColors.bt)),
          DropdownButton<T>(
            dropdownColor: AppColors.dark,
            style: const TextStyle(color: AppColors.wt),
            value: value,
            onChanged: (v) => onChanged(v as T),
            items: [
              for (final o in options) DropdownMenuItem(value: o, child: Text(text(o))),
            ],
          ),
        ],
      );
}
