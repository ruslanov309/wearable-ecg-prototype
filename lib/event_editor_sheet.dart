import 'package:flutter/material.dart';
import 'app_settings.dart';
import 'ecg_event.dart';

const eventTypes = [
  'activity',
  'chestPain',
  'medication',
  'dizziness',
  'shortnessOfBreath',
  'other',
];

String eventTypeTitle(String type) => switch (type) {
  'activity' => tr('Физическая активность'),
  'chestPain' => tr('Боль в груди'),
  'medication' => tr('Приём лекарств'),
  'dizziness' => tr('Головокружение'),
  'shortnessOfBreath' => tr('Одышка'),
  _ => tr('Другое'),
};

IconData eventTypeIcon(String type) => switch (type) {
  'activity' => Icons.directions_run,
  'chestPain' => Icons.favorite_border,
  'medication' => Icons.medication_outlined,
  'dizziness' => Icons.sentiment_dissatisfied_outlined,
  'shortnessOfBreath' => Icons.air,
  _ => Icons.more_horiz,
};

Color eventTypeColor(String type) => switch (type) {
  'activity' => Colors.blue,
  'chestPain' => Colors.pink,
  'medication' => Colors.green,
  'dizziness' => Colors.deepPurple,
  'shortnessOfBreath' => Colors.brown,
  _ => Colors.blueGrey,
};

Future<EcgEvent?> showEventEditor(BuildContext context, {EcgEvent? initial}) {
  return showModalBottomSheet<EcgEvent>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (_) => EventEditorSheet(initial: initial),
  );
}

class EventEditorSheet extends StatefulWidget {
  const EventEditorSheet({super.key, this.initial});

  final EcgEvent? initial;

  @override
  State<EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends State<EventEditorSheet> {
  late String type;
  late DateTime start;
  DateTime? end;
  late final TextEditingController customController;
  late final TextEditingController commentController;
  String? errorText;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    type = initial?.type ?? 'activity';
    start = initial?.start ?? DateTime.now();
    end = initial?.end;
    customController = TextEditingController(text: initial?.customTitle ?? '');
    commentController = TextEditingController(text: initial?.comment ?? '');
  }

  @override
  void dispose() {
    customController.dispose();
    commentController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final current = isStart ? start : end ?? start;
    final value = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (value == null) return;
    setState(() {
      final changed = DateTime(
        value.year,
        value.month,
        value.day,
        current.hour,
        current.minute,
      );
      if (isStart) {
        start = changed;
      } else {
        end = changed;
      }
    });
  }

  Future<void> _pickTime(bool isStart) async {
    final current = isStart ? start : end ?? start;
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (value == null) return;
    setState(() {
      final changed = DateTime(
        current.year,
        current.month,
        current.day,
        value.hour,
        value.minute,
      );
      if (isStart) {
        start = changed;
      } else {
        end = changed;
      }
    });
  }

  void _save() {
    if (type == 'other' && customController.text.trim().isEmpty) {
      setState(() => errorText = tr('Опишите, что произошло'));
      return;
    }
    if (end != null && end!.isBefore(start)) {
      setState(
        () => errorText = tr('Время окончания не может быть раньше начала'),
      );
      return;
    }
    final initial = widget.initial;
    Navigator.pop(
      context,
      EcgEvent(
        id: initial?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        type: type,
        start: start,
        end: end,
        customTitle: customController.text.trim(),
        comment: commentController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FractionallySizedBox(
      heightFactor: 0.94,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tr(
                      widget.initial == null
                          ? 'Добавить событие'
                          : 'Редактировать событие',
                    ),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                12,
                4,
                12,
                MediaQuery.viewInsetsOf(context).bottom + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _card(
                    title: tr('Тип события'),
                    child: Column(
                      children: eventTypes.map((item) {
                        final color = eventTypeColor(item);
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.12),
                            foregroundColor: color,
                            child: Icon(eventTypeIcon(item)),
                          ),
                          title: Text(eventTypeTitle(item)),
                          subtitle: item == 'other'
                              ? Text(tr('Своё событие'))
                              : null,
                          trailing: type == item
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF3478F6),
                                )
                              : null,
                          onTap: () => setState(() {
                            type = item;
                            errorText = null;
                          }),
                        );
                      }).toList(),
                    ),
                  ),
                  if (type == 'other') ...[
                    const SizedBox(height: 10),
                    _card(
                      title: tr('Что произошло?'),
                      child: TextField(
                        controller: customController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: tr('Например: слабость или сердцебиение'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  _card(
                    title: tr('Время события'),
                    child: Column(
                      children: [
                        _dateTimeRow(tr('Начало'), start, true),
                        const SizedBox(height: 8),
                        if (end == null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => setState(() => end = start),
                              icon: const Icon(Icons.add),
                              label: Text(tr('Добавить время окончания')),
                            ),
                          )
                        else
                          _dateTimeRow(tr('Конец'), end!, false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _card(
                    title: tr('Комментарий (необязательно)'),
                    child: TextField(
                      controller: commentController,
                      minLines: 2,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: tr('Опишите, что вы чувствовали'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check),
                    label: Text(
                      tr(
                        widget.initial == null
                            ? 'СОХРАНИТЬ СОБЫТИЕ'
                            : 'СОХРАНИТЬ ИЗМЕНЕНИЯ',
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Color(0xFF3478F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  Widget _dateTimeRow(String label, DateTime value, bool isStart) {
    final localizations = MaterialLocalizations.of(context);
    return Row(
      children: [
        SizedBox(width: 66, child: Text(label)),
        Expanded(
          child: OutlinedButton(
            onPressed: () => _pickDate(isStart),
            child: Text(localizations.formatCompactDate(value)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(
            onPressed: () => _pickTime(isStart),
            child: Text(
              localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value)),
            ),
          ),
        ),
        if (!isStart)
          IconButton(
            tooltip: tr('Удалить время окончания'),
            onPressed: () => setState(() => end = null),
            icon: const Icon(Icons.close),
          ),
      ],
    );
  }
}
