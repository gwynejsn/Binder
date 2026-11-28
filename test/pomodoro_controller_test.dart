import 'package:binder/controllers/pomodoro_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PomodoroController', () {
    late PomodoroController controller;

    setUp(() {
      controller = PomodoroController();
      controller.switchMode(PomodoroMode.sprint);
      controller.reset();
      controller.selectTodo(null);
    });

    test('starts in sprint mode with 25:00 remaining', () {
      expect(controller.mode, PomodoroMode.sprint);
      expect(controller.remaining, const Duration(minutes: 25));
      expect(controller.formatDuration(controller.remaining), '25:00');
      expect(controller.statusLabel, 'READY TO BEGIN');
      expect(controller.progress, 1.0);
      expect(controller.isRunning, false);
    });

    test('switches to rest mode with 5:00 remaining', () {
      controller.switchMode(PomodoroMode.rest);
      expect(controller.mode, PomodoroMode.rest);
      expect(controller.remaining, const Duration(minutes: 5));
      expect(controller.formatDuration(controller.remaining), '5:00');
      expect(controller.statusLabel, 'READY TO REST');
    });

    test('skip toggles between sprint and rest and stops timer', () {
      controller.toggleStartPause();
      expect(controller.isRunning, true);
      expect(controller.statusLabel, 'FOCUSING');

      controller.skip();
      expect(controller.isRunning, false);
      expect(controller.mode, PomodoroMode.rest);
      expect(controller.remaining, const Duration(minutes: 5));

      controller.skip();
      expect(controller.mode, PomodoroMode.sprint);
      expect(controller.remaining, const Duration(minutes: 25));
    });

    test('toggleStartPause starts and pauses cleanly and reset restores full duration', () {
      controller.toggleStartPause();
      expect(controller.isRunning, true);

      controller.toggleStartPause();
      expect(controller.isRunning, false);

      controller.reset();
      expect(controller.isRunning, false);
      expect(controller.remaining, const Duration(minutes: 25));
      expect(controller.statusLabel, 'READY TO BEGIN');
    });
  });
}
