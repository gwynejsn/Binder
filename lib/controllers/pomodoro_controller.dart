import 'dart:async';

import 'package:binder/controllers/todo_controller.dart';
import 'package:binder/models/todo_item.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum PomodoroMode { sprint, rest }

class PomodoroCompletionEvent {
  final PomodoroMode completedMode;
  final TodoItem? completedTask;

  const PomodoroCompletionEvent({
    required this.completedMode,
    this.completedTask,
  });
}

class PomodoroController extends ChangeNotifier {
  static final PomodoroController _instance = PomodoroController._internal();

  factory PomodoroController() => _instance;

  PomodoroController._internal();

  static const Duration sprintDuration = Duration(minutes: 25);
  static const Duration restDuration = Duration(minutes: 5);

  final TodoController _todoController = TodoController();

  PomodoroMode _mode = PomodoroMode.sprint;
  Duration _remaining = sprintDuration;
  bool _isRunning = false;
  DateTime? _targetEndTime;
  Timer? _ticker;

  String? _selectedTodoId;
  bool _hasManuallyClearedTodo = false;
  int _completedSprints = 0;

  PomodoroCompletionEvent? _lastCompletionEvent;
  PomodoroCompletionEvent? get lastCompletionEvent => _lastCompletionEvent;

  void clearCompletionEvent() {
    _lastCompletionEvent = null;
  }

  PomodoroMode get mode => _mode;
  Duration get totalDuration =>
      _mode == PomodoroMode.sprint ? sprintDuration : restDuration;
  Duration get remaining => _remaining;
  bool get isRunning => _isRunning;
  int get completedSprints => _completedSprints;

  /// Progress from 1.0 (full) down to 0.0 (finished)
  double get progress {
    final totalMs = totalDuration.inMilliseconds;
    if (totalMs <= 0) return 0;
    return (_remaining.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  bool get isAtInitialState => !_isRunning && _remaining == totalDuration;

  String get statusLabel {
    if (_isRunning) {
      return _mode == PomodoroMode.sprint ? 'FOCUSING' : 'RESTING';
    }
    if (_remaining < totalDuration) {
      return 'PAUSED';
    }
    return _mode == PomodoroMode.sprint ? 'READY TO BEGIN' : 'READY TO REST';
  }

  TodoItem? get selectedTodo {
    final todos = _todoController.allTodos;
    if (todos.isEmpty) return null;

    if (_selectedTodoId != null) {
      final idx = todos.indexWhere((t) => t.id == _selectedTodoId);
      if (idx != -1) {
        return todos[idx];
      }
      _selectedTodoId = null;
    }

    if (!_hasManuallyClearedTodo) {
      final activeIdx = todos.indexWhere((t) => !t.isCompleted);
      if (activeIdx != -1) {
        _selectedTodoId = todos[activeIdx].id;
        return todos[activeIdx];
      }
    }

    return null;
  }

  void selectTodo(String? todoId) {
    if (todoId == null) {
      _selectedTodoId = null;
      _hasManuallyClearedTodo = true;
    } else {
      _selectedTodoId = todoId;
      _hasManuallyClearedTodo = false;
    }
    notifyListeners();
  }

  void refresh() {
    notifyListeners();
  }

  void switchMode(PomodoroMode newMode) {
    if (_mode == newMode && isAtInitialState) return;
    _stopTicker();
    _mode = newMode;
    _remaining = totalDuration;
    notifyListeners();
  }

  void toggleStartPause() {
    if (_isRunning) {
      _pause();
    } else {
      _start();
    }
  }

  void _start() {
    if (_isRunning) return;
    if (_remaining <= Duration.zero) {
      _remaining = totalDuration;
    }

    _isRunning = true;
    _targetEndTime = DateTime.now().add(_remaining);
    _ticker?.cancel();
    _ticker = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _onTick(),
    );
    notifyListeners();
  }

  void _pause() {
    if (!_isRunning) return;
    _syncRemainingFromClock();
    _stopTicker();
    notifyListeners();
  }

  void reset() {
    _stopTicker();
    _remaining = totalDuration;
    notifyListeners();
  }

  void skip() {
    _stopTicker();
    _mode = _mode == PomodoroMode.sprint
        ? PomodoroMode.rest
        : PomodoroMode.sprint;
    _remaining = totalDuration;
    notifyListeners();
  }

  Future<void> toggleSelectedTodoComplete() async {
    final todo = selectedTodo;
    if (todo == null) return;
    await _todoController.toggleComplete(todo, !todo.isCompleted);
    notifyListeners();
  }

  void _onTick() {
    _syncRemainingFromClock();
    if (_remaining <= Duration.zero) {
      unawaited(_handleTimerFinished());
    } else {
      notifyListeners();
    }
  }

  void _syncRemainingFromClock() {
    final end = _targetEndTime;
    if (end == null) return;
    final diff = end.difference(DateTime.now());
    _remaining = diff.isNegative ? Duration.zero : diff;
  }

  Future<void> _handleTimerFinished() async {
    _stopTicker();
    final finishedMode = _mode;
    TodoItem? updatedTodo = selectedTodo;

    HapticFeedback.mediumImpact();

    if (finishedMode == PomodoroMode.sprint) {
      _completedSprints++;
      if (updatedTodo != null) {
        updatedTodo = updatedTodo.copyWith(
          completedPomodoros: updatedTodo.completedPomodoros + 1,
        );
        await _todoController.updateTodo(updatedTodo);
      }
      _mode = PomodoroMode.rest;
    } else {
      _mode = PomodoroMode.sprint;
    }

    _remaining = totalDuration;
    _lastCompletionEvent = PomodoroCompletionEvent(
      completedMode: finishedMode,
      completedTask: updatedTodo,
    );
    notifyListeners();
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _isRunning = false;
    _targetEndTime = null;
  }

  String formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 359999);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
