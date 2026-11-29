import 'package:binder/controllers/todo_controller.dart';
import 'package:binder/models/todo_item.dart';
import 'package:flutter/foundation.dart';

class CalendarController extends ChangeNotifier {
  final TodoController _todoController = TodoController();

  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  DateTime get focusedDay => _focusedDay;
  DateTime get selectedDay => _selectedDay;

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<TodoItem> todaysTodos(DateTime day) {
    return _todoController.allTodos
        .where((todo) => todo.deadline != null && _isSameDay(todo.deadline!, day))
        .toList();
  }

  List<TodoItem> get selectedDayTodos => todaysTodos(_selectedDay);

  void selectDay(DateTime selectedDay, DateTime focusedDay) {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
    notifyListeners();
  }

  void changePage(DateTime focusedDay) {
    _focusedDay = focusedDay;
    notifyListeners();
  }

  void jumpToday() {
    final now = DateTime.now();
    _focusedDay = now;
    _selectedDay = now;
    notifyListeners();
  }

  Future<void> refresh() async {
    await _todoController.loadTodos();
    notifyListeners();
  }
}