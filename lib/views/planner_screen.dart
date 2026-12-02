import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/nutrition_data.dart';
import '../theme/app_theme.dart';


void main() => runApp(const CalendarApp());

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weekly Calendar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppTheme.lightGreen,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppTheme.darkGreen,
          primary: AppTheme.darkGreen,
          secondary: AppTheme.mediumGreen,
          surface: Colors.white,
          error: AppTheme.mutedRed,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppTheme.lightGreen,
          foregroundColor: AppTheme.darkBrown,
          elevation: 0,
          centerTitle: true,
        ),
        floatingActionButtonTheme:
            const FloatingActionButtonThemeData(
          backgroundColor: AppTheme.darkGreen,
          foregroundColor: Colors.white,
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppTheme.darkGreen;
            }
            return null;
          }),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppTheme.darkBrown),
          bodyMedium: TextStyle(color: AppTheme.darkBrown),
          titleLarge: TextStyle(
            color: AppTheme.darkBrown,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: TextStyle(
            color: AppTheme.darkBrown,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            color: AppTheme.darkBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: const WeeklyCalendarScreen(),
    );
  }
}

/// Simple event model. Fields are mutable so events can be edited in place.
class CalendarEvent {
  String title;
  TimeOfDay? time;
  bool completed;

  CalendarEvent(this.title, {this.time, this.completed = false});

  /// Converts this event (plus the day it belongs to) into a JSON map.
  Map<String, dynamic> toJson(DateTime date) => {
    'date':
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}',
    'title': title,
    'time': time == null
        ? null
        : '${time!.hour.toString().padLeft(2, '0')}:'
              '${time!.minute.toString().padLeft(2, '0')}',
    'completed': completed,
  };

  /// Builds an event from a JSON map. Returns null for malformed entries.
  static ({DateTime date, CalendarEvent event})? fromJson(
    Map<String, dynamic> json,
  ) {
    final dateStr = json['date'];
    final title = json['title'];
    if (dateStr is! String || title is! String) return null;

    final parsed = DateTime.tryParse(dateStr);
    if (parsed == null) return null;
    final date = DateTime(parsed.year, parsed.month, parsed.day);

    TimeOfDay? time;
    final timeStr = json['time'];
    if (timeStr is String) {
      final parts = timeStr.split(':');
      if (parts.length == 2) {
        final h = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        if (h != null && m != null) time = TimeOfDay(hour: h, minute: m);
      }
    }

    return (
      date: date,
      event: CalendarEvent(
        title,
        time: time,
        completed: json['completed'] == true,
      ),
    );
  }
}

/// Reads and writes every calendar event to allEvents.json in the app's
/// documents folder (from path_provider), which is private to the app and
/// kept between launches on Android and iOS.
class EventStorage {
  static const fileName = 'allEvents.json';

  /// Writes are chained so two quick changes never write at the same time.
  static Future<void> _pendingWrite = Future.value();

  /// Cached so the documents folder is only looked up once.
  static Future<File>? _fileFuture;

  static Future<File> _getFile() => _fileFuture ??= () async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }();

  /// Checks whether allEvents.json exists and creates it (with an empty
  /// list) if it does not.
  static Future<File?> _ensureFile() async {
    if (kIsWeb) return null; // path_provider has no documents folder on web
    final file = await _getFile();
    if (!await file.exists()) {
      await file.create(recursive: true);
      await file.writeAsString('[]');
    }
    return file;
  }

  /// Loads all events from the file, grouped by date.
  static Future<Map<DateTime, List<CalendarEvent>>> load() async {
    final result = <DateTime, List<CalendarEvent>>{};
    try {
      final file = await _ensureFile();
      if (file == null) return result;

      final contents = await file.readAsString();
      if (contents.trim().isEmpty) return result;

      final decoded = jsonDecode(contents);
      if (decoded is! List) return result;

      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final entry = CalendarEvent.fromJson(item);
        if (entry == null) continue;
        result.putIfAbsent(entry.date, () => []).add(entry.event);
      }
    } catch (e) {
      debugPrint('Could not load $fileName: $e');
    }
    return result;
  }

  /// Overwrites the file with every event currently on the calendar.
  static Future<void> save(Map<DateTime, List<CalendarEvent>> events) {
    // Snapshot now so later in-memory edits don't change what is written.
    final data = [
      for (final entry in events.entries)
        for (final event in entry.value) event.toJson(entry.key),
    ];
    final json = const JsonEncoder.withIndent('  ').convert(data);

    _pendingWrite = _pendingWrite.then((_) async {
      try {
        final file = await _ensureFile();
        await file?.writeAsString(json);
      } catch (e) {
        debugPrint('Could not save $fileName: $e');
      }
    });
    return _pendingWrite;
  }
}

// ---------- Nutrition totals ----------

/// Totals `calories`, `protein_g`, `carbohydrate_g` and `fat_g` for every
/// event in allEvents.json dated from [startDate] to [endDate] (both
/// inclusive, compared by date only).
///
/// [startDate] defaults to 1/1/2000 and [endDate] to `now`
/// (DateTime.now() at the time of the call). Each event's
/// title is looked up by `name` in nutrition.csv; duplicates are counted
/// once per event. Titles not found in the CSV are skipped and empty cells
/// count as 0.
///
/// Returns one key/value pair per field, e.g. `MapEntry('calories', 1250.0)`.
Future<List<MapEntry<String, double>>> sumNutritionForEvents({
  DateTime? startDate,
  DateTime? endDate,
  NutritionData? nutritionData,
}) =>
    _sumNutrition(
      startDate: startDate,
      endDate: endDate,
      nutritionData: nutritionData,
      completedOnly: false,
    );

/// Same as [sumNutritionForEvents], but only counts events whose
/// `completed` field is true.
Future<List<MapEntry<String, double>>> sumCompletedNutritionForEvents({
  DateTime? startDate,
  DateTime? endDate,
  NutritionData? nutritionData,
}) =>
    _sumNutrition(
      startDate: startDate,
      endDate: endDate,
      nutritionData: nutritionData,
      completedOnly: true,
    );

Future<List<MapEntry<String, double>>> _sumNutrition({
  DateTime? startDate,
  DateTime? endDate,
  NutritionData? nutritionData,
  required bool completedOnly,
}) async {
  // Dart only allows constant default values, so the "default to now"
  // value is captured here and used whenever endDate is not given.
  final DateTime now = DateTime.now();
  final start = startDate ?? DateTime(2000, 1, 1);
  final end = endDate ?? now;
  final startDay = DateTime(start.year, start.month, start.day);
  final endDay = DateTime(end.year, end.month, end.day);

  final data = nutritionData ??
      await (_WeeklyCalendarScreenState._nutritionFuture ??=
          NutritionData.fromAsset(_WeeklyCalendarScreenState._nutritionAsset));

  // Let any queued save finish so the file reflects the latest edits.
  await EventStorage._pendingWrite;
  final events = await EventStorage.load();

  final totals = <String, double>{
    for (final field in NutritionData.macroFields) field: 0.0,
  };

  for (final entry in events.entries) {
    final day = entry.key;
    if (day.isBefore(startDay) || day.isAfter(endDay)) continue;

    for (final event in entry.value) {
      if (completedOnly && !event.completed) continue;

      final Map<String, Object?> values;
      try {
        values = data.getFieldValues(event.title);
      } on ArgumentError {
        debugPrint('No nutrition entry for "${event.title}"; skipped.');
        continue;
      }

      for (final field in NutritionData.macroFields) {
        totals[field] = totals[field]! + ((values[field] as double?) ?? 0.0);
      }
    }
  }

  return totals.entries.toList();
}

class WeeklyCalendarScreen extends StatefulWidget {
  const WeeklyCalendarScreen({super.key, this.nutritionData});

  /// Optional pre-loaded data. If null, the screen loads it from the asset
  /// the first time the add/edit dialog is opened.
  final NutritionData? nutritionData;

  @override
  State<WeeklyCalendarScreen> createState() => _WeeklyCalendarScreenState();
}

class _WeeklyCalendarScreenState extends State<WeeklyCalendarScreen> {
  int _navIndex = 0;

  late DateTime _weekStart; // Always a Sunday, time stripped.
  late DateTime _selectedDay;

  /// Events keyed by date-only DateTime.
  final Map<DateTime, List<CalendarEvent>> _events = {};

  static const _dayLabels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _nutritionAsset = 'assets/files/nutrition.csv';

  /// Max rows shown in the selector; typing narrows the list further.
  static const _maxResults = 50;

  /// Loaded once and shared by every instance of this screen.
  static Future<NutritionData>? _nutritionFuture;

  Future<NutritionData> _loadNutrition() {
    final provided = widget.nutritionData;
    if (provided != null) return Future.value(provided);
    return _nutritionFuture ??= NutritionData.fromAsset(_nutritionAsset);
  }

  @override
  void initState() {
    super.initState();
    final today = _dateOnly(DateTime.now());
    _selectedDay = today;
    _weekStart = _startOfWeek(today);
    _loadEvents();
  }

  // ---------- Persistence ----------

  /// Populates the calendar from allEvents.json when the screen starts.
  Future<void> _loadEvents() async {
    final loaded = await EventStorage.load();
    if (!mounted) return;
    setState(() {
      _events
        ..clear()
        ..addAll(loaded);
    });
  }

  /// Writes the current events to allEvents.json.
  void _saveEvents() => EventStorage.save(_events);

  // ---------- Date helpers ----------

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// DateTime.weekday: Mon = 1 ... Sun = 7, so `% 7` makes Sunday = 0.
  DateTime _startOfWeek(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday % 7));

  /// Built with the calendar constructor (not Duration) so DST shifts
  /// never push a date off by one.
  List<DateTime> get _weekDays => List.generate(
    7,
    (i) => DateTime(_weekStart.year, _weekStart.month, _weekStart.day + i),
  );

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _weekRangeLabel() {
    final start = _weekDays.first;
    final end = _weekDays.last;
    final startMonth = _monthNames[start.month - 1].substring(0, 3);
    final endMonth = _monthNames[end.month - 1].substring(0, 3);
    if (start.year != end.year) {
      return '$startMonth ${start.day}, ${start.year} – $endMonth ${end.day}, ${end.year}';
    }
    if (start.month != end.month) {
      return '$startMonth ${start.day} – $endMonth ${end.day}, ${end.year}';
    }
    return '${_monthNames[start.month - 1]} ${start.day} – ${end.day}, ${end.year}';
  }

  // ---------- Actions ----------

  void _changeWeek(int offset) {
    setState(() {
      _weekStart = DateTime(
        _weekStart.year,
        _weekStart.month,
        _weekStart.day + 7 * offset,
      );
      // Keep the same weekday selected in the new week.
      _selectedDay = DateTime(
        _selectedDay.year,
        _selectedDay.month,
        _selectedDay.day + 7 * offset,
      );
    });
  }

  void _goToToday() {
    final today = _dateOnly(DateTime.now());
    setState(() {
      _selectedDay = today;
      _weekStart = _startOfWeek(today);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDay = _dateOnly(picked);
        _weekStart = _startOfWeek(picked);
      });
    }
  }

  /// Incomplete events first, then by time (all-day events lead each group).
  List<CalendarEvent> _eventsFor(DateTime day) {
    final list = List<CalendarEvent>.from(_events[_dateOnly(day)] ?? []);
    list.sort((a, b) {
      if (a.completed != b.completed) return a.completed ? 1 : -1;
      if (a.time == null && b.time == null) return 0;
      if (a.time == null) return -1;
      if (b.time == null) return 1;
      return (a.time!.hour * 60 + a.time!.minute).compareTo(
        b.time!.hour * 60 + b.time!.minute,
      );
    });
    return list;
  }

  /// Shared add/edit dialog. Returns the chosen title and time, or null
  /// if cancelled. The title is picked from a list filtered by
  /// [NutritionData.searchNames] as the user types.
  Future<({String title, TimeOfDay? time})?> _showEventDialog({
    CalendarEvent? existing,
  }) async {
    final NutritionData data;
    try {
      data = await _loadNutrition();
    } catch (e) {
      _nutritionFuture = null; // allow a retry next time
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load foods: $e')),
        );
      }
      return null;
    }
    if (!mounted) return null;

    String? selected = existing?.title;
    TimeOfDay? time = existing?.time;
    final isEditing = existing != null;

    // Start the search with the current title so it's visible when editing.
    var query = existing?.title ?? '';

    // If the event's title is no longer in the data, still offer it.
    final missingTitle =
        (selected != null && !data.getNames().contains(selected))
            ? selected
            : null;

    return showDialog<({String title, TimeOfDay? time})>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final theme = Theme.of(ctx);
          final matches = data.searchNames(query);
          final shown = <String>[
            if (missingTitle != null) missingTitle,
            ...matches.take(_maxResults),
          ];

          return AlertDialog(
            title: Text(
              '${isEditing ? 'Edit' : 'New'} event · '
              '${_dayLabels[_selectedDay.weekday % 7]} '
              '${_selectedDay.month}/${_selectedDay.day}',
              style: const TextStyle(color: AppTheme.darkBrown),
            ),
            content: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: query,
                    autofocus: !isEditing,
                    decoration: const InputDecoration(
                      labelText: 'Search foods',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) =>
                        setDialogState(() => query = value),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 240,
                    child: shown.isEmpty
                        ? Center(
                            child: Text(
                              'No matches for "$query".',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppTheme.mediumGreen,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: shown.length,
                            itemBuilder: (_, i) {
                              final name = shown[i];
                              final isSelected = name == selected;
                              return ListTile(
                                dense: true,
                                title: Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.darkBrown,
                                  ),
                                ),
                                selected: isSelected,
                                selectedTileColor: AppTheme.lightGreen,
                                trailing: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: AppTheme.darkGreen,
                                      )
                                    : null,
                                onTap: () =>
                                    setDialogState(() => selected = name),
                              );
                            },
                          ),
                  ),
                  if (matches.length > _maxResults)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Showing $_maxResults of ${matches.length}. '
                        'Keep typing to narrow it down.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.mediumGreen,
                        ),
                      ),
                    ),
                  if (selected != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Selected: $selected',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: AppTheme.darkBrown,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(
                          Icons.access_time,
                          color: AppTheme.darkGreen,
                        ),
                        label: Text(
                          time == null
                              ? 'Add time (optional)'
                              : time!.format(ctx),
                        ),
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: ctx,
                            initialTime: time ?? TimeOfDay.now(),
                          );
                          if (t != null) setDialogState(() => time = t);
                        },
                      ),
                      if (time != null)
                        IconButton(
                          tooltip: 'Clear time',
                          icon: const Icon(
                            Icons.close,
                            color: AppTheme.mutedRed,
                          ),
                          onPressed: () => setDialogState(() => time = null),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppTheme.darkGreen),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.darkGreen,
                  foregroundColor: Colors.white,
                ),
                onPressed: selected == null
                    ? null
                    : () => Navigator.pop(ctx, (title: selected!, time: time)),
                child: Text(isEditing ? 'Save' : 'Add'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addEvent() async {
    final result = await _showEventDialog();
    if (result == null) return;
    setState(() {
      _events
          .putIfAbsent(_dateOnly(_selectedDay), () => [])
          .add(CalendarEvent(result.title, time: result.time));
    });
    _saveEvents();
  }

  Future<void> _editEvent(CalendarEvent event) async {
    final result = await _showEventDialog(existing: event);
    if (result == null) return;
    setState(() {
      event.title = result.title;
      event.time = result.time;
    });
    _saveEvents();
  }

  void _toggleComplete(CalendarEvent event) {
    setState(() => event.completed = !event.completed);
    _saveEvents();
  }

  void _deleteEvent(CalendarEvent event) {
    final day = _dateOnly(_selectedDay);
    final list = _events[day];
    if (list == null) return;
    final index = list.indexOf(event);
    if (index == -1) return;

    setState(() {
      list.removeAt(index);
      if (list.isEmpty) _events.remove(day);
    });
    _saveEvents();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${event.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() {
                final l = _events.putIfAbsent(day, () => []);
                l.insert(index.clamp(0, l.length), event);
              });
              _saveEvents();
            },
          ),
        ),
      );
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildCalendarPage(context),
      _buildPlaceholderPage(Icons.check_circle_outline, 'Tasks'),
      _buildPlaceholderPage(Icons.settings_outlined, 'Settings'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          ['Calendar', 'Home', 'Settings'][_navIndex],
          style: const TextStyle(
            color: AppTheme.darkBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: _navIndex == 0
            ? [
                IconButton(
                  tooltip: 'Pick a date',
                  icon: const Icon(
                    Icons.calendar_month,
                    color: AppTheme.darkGreen,
                  ),
                  onPressed: _pickDate,
                ),
                TextButton(
                  onPressed: _goToToday,
                  child: const Text(
                    'Today',
                    style: TextStyle(color: AppTheme.darkGreen),
                  ),
                ),
              ]
            : null,
      ),
      body: IndexedStack(index: _navIndex, children: pages),
      floatingActionButton: _navIndex == 0
          ? FloatingActionButton(
              tooltip: 'Add event',
              onPressed: _addEvent,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildCalendarPage(BuildContext context) {
    final theme = Theme.of(context);
    final events = _eventsFor(_selectedDay);

    return GestureDetector(
      // Swipe left/right to change week.
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v < -200) _changeWeek(1);
        if (v > 200) _changeWeek(-1);
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                color: AppTheme.darkGreen,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.mediumGreen,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Weekly Planner',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.lightGreen,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.mutedRed,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: AppTheme.mutedRed,
                      size: 19,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Week navigation header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous week',
                  icon: const Icon(
                    Icons.chevron_left,
                    color: AppTheme.darkGreen,
                  ),
                  onPressed: () => _changeWeek(-1),
                ),
                Expanded(
                  child: Text(
                    _weekRangeLabel(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.darkBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next week',
                  icon: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.darkGreen,
                  ),
                  onPressed: () => _changeWeek(1),
                ),
              ],
            ),
          ),

          // 7-column week grid, Sunday through Saturday
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: _weekDays
                  .map((day) => Expanded(child: _buildDayCell(day)))
                  .toList(),
            ),
          ),

          const Divider(
            height: 24,
            color: AppTheme.mediumGreen,
          ),

          // Selected day's events
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'][_selectedDay.weekday % 7]}, '
                '${_monthNames[_selectedDay.month - 1]} ${_selectedDay.day}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppTheme.darkBrown,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: events.isEmpty
                ? Center(
                    child: Text(
                      'No events. Tap + to add one.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mediumGreen,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: events.length,
                    itemBuilder: (context, i) =>
                        _buildEventTile(theme, events[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventTile(ThemeData theme, CalendarEvent e) {
    final muted = AppTheme.mediumGreen;

    return Dismissible(
      key: ObjectKey(e),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppTheme.mutedRed.withValues(alpha: 0.15),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete,
          color: AppTheme.mutedRed,
        ),
      ),
      onDismissed: (_) => _deleteEvent(e),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.mediumGreen,
            width: 1,
          ),
        ),
        child: ListTile(
          onTap: () => _editEvent(e),
          leading: Checkbox(
            value: e.completed,
            onChanged: (_) => _toggleComplete(e),
          ),
          title: Text(
            e.title,
            style: e.completed
                ? TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: muted,
                  )
                : const TextStyle(color: AppTheme.darkBrown),
          ),
          subtitle: Text(
            e.time?.format(context) ?? 'All day',
            style: TextStyle(
              color: e.completed ? muted : AppTheme.darkGreen,
            ),
          ),
          trailing: PopupMenuButton<String>(
            tooltip: 'Event options',
            onSelected: (action) {
              switch (action) {
                case 'edit':
                  _editEvent(e);
                case 'complete':
                  _toggleComplete(e);
                case 'delete':
                  _deleteEvent(e);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(
                    Icons.edit_outlined,
                    color: AppTheme.darkGreen,
                  ),
                  title: Text('Edit'),
                ),
              ),
              PopupMenuItem(
                value: 'complete',
                child: ListTile(
                  leading: Icon(
                    e.completed ? Icons.undo : Icons.check_circle_outline,
                    color: AppTheme.darkGreen,
                  ),
                  title: Text(e.completed ? 'Mark incomplete' : 'Mark complete'),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: const ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: AppTheme.mutedRed,
                  ),
                  title: Text(
                    'Delete',
                    style: TextStyle(color: AppTheme.mutedRed),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayCell(DateTime day) {
    final theme = Theme.of(context);
    final isSelected = _isSameDay(day, _selectedDay);
    final isToday = _isSameDay(day, DateTime.now());
    final dayEvents = _events[_dateOnly(day)] ?? const <CalendarEvent>[];
    final hasEvents = dayEvents.isNotEmpty;
    final allDone = hasEvents && dayEvents.every((e) => e.completed);

    final bg = isSelected ? AppTheme.darkGreen : Colors.transparent;
    final fg = isSelected
        ? Colors.white
        : (isToday ? AppTheme.mutedRed : AppTheme.darkBrown);
    final dotColor = isSelected ? Colors.white : AppTheme.darkGreen;

    return GestureDetector(
      onTap: () => setState(() => _selectedDay = day),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: isToday && !isSelected
              ? Border.all(color: AppTheme.mutedRed, width: 1.5)
              : null,
        ),
        child: Column(
          children: [
            Text(
              _dayLabels[day.weekday % 7],
              style: theme.textTheme.labelSmall?.copyWith(color: fg),
            ),
            const SizedBox(height: 6),
            Text(
              '${day.day}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            // Event indicator: filled dot = pending events, ring = all done.
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasEvents && !allDone ? dotColor : Colors.transparent,
                border: allDone ? Border.all(color: dotColor) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderPage(IconData icon, String label) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: AppTheme.mediumGreen),
          const SizedBox(height: 12),
          Text(
            '$label screen',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppTheme.darkBrown,
            ),
          ),
        ],
      ),
    );
  }
}
