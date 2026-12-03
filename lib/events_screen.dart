import 'package:flutter/material.dart';
import 'app_settings.dart';
import 'ecg_event.dart';
import 'event_editor_sheet.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List<EcgEvent> events = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final loaded = await EventStore.load();
    if (!mounted) return;
    setState(() {
      events = loaded;
      loading = false;
    });
  }

  Future<void> _editEvent(EcgEvent event) async {
    final edited = await showEventEditor(context, initial: event);
    if (edited == null) return;
    final index = events.indexWhere((item) => item.id == event.id);
    if (index < 0) return;
    setState(() {
      events[index] = edited;
      events.sort((a, b) => b.start.compareTo(a.start));
    });
    await EventStore.save(events);
  }

  String _dateTime(DateTime value) {
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatCompactDate(value);
    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value));
    return '$date · $time';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('События')),
        backgroundColor: Color(0xFF3478F6),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : events.isEmpty
          ? Center(child: Text(tr('Событий пока нет')))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final color = eventTypeColor(event.type);
                final title =
                    event.type == 'other' && event.customTitle.isNotEmpty
                    ? event.customTitle
                    : eventTypeTitle(event.type);
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onLongPress: () => _editEvent(event),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.12),
                            foregroundColor: color,
                            child: Icon(eventTypeIcon(event.type)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(_dateTime(event.start)),
                                if (event.end != null)
                                  Text(
                                    '${tr('Конец')}: ${_dateTime(event.end!)}',
                                  ),
                                if (event.comment.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(event.comment),
                                ],
                                const SizedBox(height: 6),
                                Text(
                                  tr('Удерживайте для редактирования'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.edit_outlined, size: 20),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
