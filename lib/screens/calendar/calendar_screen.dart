import 'package:binder/controllers/calendar_controller.dart';
import 'package:binder/models/todo_item.dart';
import 'package:binder/screens/todo/todo_detail_screen.dart';
import 'package:binder/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => CalendarScreenState();
}

class CalendarScreenState extends State<CalendarScreen> {
  final CalendarController _calendarController = CalendarController();

  static const _months = [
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

  static const _weekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _calendarController.addListener(_onControllerChanged);
    _calendarController.refresh();
  }

  @override
  void dispose() {
    _calendarController.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    _calendarController.selectDay(selectedDay, focusedDay);
  }

  void _onPageChanged(DateTime focusedDay) {
    _calendarController.changePage(focusedDay);
  }

  void _jumpToToday() {
    _calendarController.jumpToday();
  }

  Future<void> _openTodoDetail(TodoItem todo) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TodoDetailScreen(todo: todo),
      ),
    );
    await _calendarController.refresh();
  }

  String _formatDeadlineLabel(DateTime deadline) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(deadline.year, deadline.month, deadline.day);
    final shortMonth = _months[deadline.month - 1].substring(0, 3);
    final dateText = '$shortMonth ${deadline.day}, ${deadline.year}';

    if (target == today) return 'Due today · $dateText';
    if (target.isBefore(today)) return 'Overdue · $dateText';
    return 'Due · $dateText';
  }

  Widget _calendarHeader() {
    final focusedDay = _calendarController.focusedDay;
    final monthLabel = '${_months[focusedDay.month - 1]} ${focusedDay.year}';

    return Row(
      children: [
        IconButton(
          onPressed: () {
            _onPageChanged(DateTime(focusedDay.year, focusedDay.month - 1, 1));
          },
          icon: const Icon(Icons.chevron_left, color: AppTheme.textSecondary),
        ),
        Expanded(
          child: Text(
            monthLabel,
            textAlign: TextAlign.center,
            style: AppTheme.sans(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        GestureDetector(
          onTap: _jumpToToday,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.terracotta.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Today',
              style: AppTheme.sans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.terracottaLight,
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () {
            _onPageChanged(DateTime(focusedDay.year, focusedDay.month + 1, 1));
          },
          icon: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _calendar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          _calendarHeader(),
          const SizedBox(height: 8),
          TableCalendar<TodoItem>(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _calendarController.focusedDay,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerVisible: false,
            selectedDayPredicate: (day) =>
                isSameDay(_calendarController.selectedDay, day),
            eventLoader: _calendarController.todaysTodos,
            onDaySelected: _onDaySelected,
            onPageChanged: _onPageChanged,
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: AppTheme.sans(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
              weekendStyle: AppTheme.sans(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
                        
            calendarStyle: CalendarStyle(
              defaultTextStyle: AppTheme.sans(),
              weekendTextStyle: AppTheme.sans(),
              outsideTextStyle: AppTheme.sans(color: AppTheme.textTertiary),
              defaultDecoration: BoxDecoration(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(12),
              ),
              weekendDecoration: BoxDecoration(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(12),
              ),
              outsideDecoration: BoxDecoration(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(12),
              ),
              selectedDecoration: BoxDecoration(
                color: AppTheme.terracottaLight,
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(12),
              ),
              selectedTextStyle: AppTheme.sans(
                color: AppTheme.background,
                fontWeight: FontWeight.bold,
              ),
              todayDecoration: BoxDecoration(
                border: Border.all(color: AppTheme.terracottaLight),
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(12),
              ),
              todayTextStyle: AppTheme.sans(
                color: AppTheme.terracottaLight,
                fontWeight: FontWeight.w600,
              ),
              markerSize: 5,
              markersMaxCount: 1,
              markerDecoration: const BoxDecoration(
                color: AppTheme.terracottaLight,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskCard(TodoItem todo) {
    final deadline = todo.deadline;
    final isToday = deadline != null && isSameDay(deadline, DateTime.now());

    return GestureDetector(
      onTap: () => _openTodoDetail(todo),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isToday ? 'DEADLINE TODAY' : 'DEADLINE',
              style: AppTheme.overline(
                fontSize: 10,
                color: AppTheme.terracottaLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              todo.title,
              style: AppTheme.sans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  deadline != null ? _formatDeadlineLabel(deadline) : '',
                  style: AppTheme.sans(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _todoList(List<TodoItem> dayTasks) {
    if (dayTasks.isEmpty) {
      return Center(
        child: Text(
          'A clear day starts with one small step.',
          style: AppTheme.sans(fontSize: 13, color: AppTheme.textSecondary),
        ),
      );
    }

    return ListView.builder(
      itemCount: dayTasks.length,
      itemBuilder: (context, index) => _taskCard(dayTasks[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _calendarController.selectedDay;
    final dayTasks = _calendarController.selectedDayTodos;
    final selectedDateText =
        '${_weekDays[selected.weekday - 1]}, ${_months[selected.month - 1]} ${selected.day}';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                'A LITTLE STRUCTURE, MORE CLARITY',
                style: AppTheme.overline(color: AppTheme.terracottaLight),
              ),
              const SizedBox(height: 4),
              Text(
                'Timeline & Calendar',
                style: AppTheme.serif(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              Text(
                'Your days, brought together',
                style: AppTheme.sans(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              _calendar(),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedDateText,
                    style: AppTheme.sans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${dayTasks.length} ${dayTasks.length == 1 ? 'task' : 'tasks'}',
                    style: AppTheme.sans(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(child: _todoList(dayTasks)),
            ],
          ),
        ),
      ),
    );
  }
}