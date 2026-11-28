import 'dart:math' as math;

import 'package:binder/controllers/binder_controller.dart';
import 'package:binder/controllers/pomodoro_controller.dart';
import 'package:binder/controllers/todo_controller.dart';
import 'package:binder/models/todo_item.dart';
import 'package:binder/theme/app_theme.dart';
import 'package:binder/utils/color_utils.dart';
import 'package:binder/utils/photo_utils.dart';
import 'package:flutter/material.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  final PomodoroController _pomodoroController = PomodoroController();
  final TodoController _todoController = TodoController();

  @override
  void initState() {
    super.initState();
    _pomodoroController.addListener(_onPomodoroUpdated);
  }

  @override
  void dispose() {
    _pomodoroController.removeListener(_onPomodoroUpdated);
    super.dispose();
  }

  void _onPomodoroUpdated() {
    if (!mounted) return;

    final completion = _pomodoroController.lastCompletionEvent;
    if (completion != null) {
      _pomodoroController.clearCompletionEvent();
      final isSprintDone = completion.completedMode == PomodoroMode.sprint;
      final taskTitle = completion.completedTask?.title;

      final message = isSprintDone
          ? (taskTitle != null
                ? 'Sprint complete for "$taskTitle"! Take a 5m break.'
                : 'Sprint complete! Time for a 5m break.')
          : 'Break finished! Ready for your next sprint.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: AppTheme.sans(fontSize: 13, color: AppTheme.textPrimary),
          ),
          backgroundColor: AppTheme.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }

    setState(() {});
  }

  Color get _activeAccent => _pomodoroController.mode == PomodoroMode.sprint
      ? AppTheme.terracotta
      : AppTheme.sage;

  Color get _activeAccentLight =>
      _pomodoroController.mode == PomodoroMode.sprint
      ? AppTheme.terracottaLight
      : AppTheme.sageLight;

  void _openTaskPickerSheet() {
    final activeTodos = _todoController.allTodos
        .where((t) => !t.isCompleted)
        .toList();
    final selectedId = _pomodoroController.selectedTodo?.id;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceElevated,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppTheme.border),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Focus Task',
                      style: AppTheme.serifHeading(fontSize: 20),
                    ),
                    TextButton(
                      onPressed: () {
                        _pomodoroController.selectTodo(null);
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Free Focus',
                        style: AppTheme.sans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.terracottaLight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (activeTodos.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 36,
                            color: AppTheme.textTertiary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No active tasks available',
                            style: AppTheme.sans(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Create a task in the Todo tab or use Free Focus.',
                            style: AppTheme.sans(
                              fontSize: 12,
                              color: AppTheme.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.45,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: activeTodos.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, index) {
                        final todo = activeTodos[index];
                        final isSelected = todo.id == selectedId;
                        final binder = todo.binderId != null
                            ? BinderController().getBinderById(todo.binderId!)
                            : null;

                        return GestureDetector(
                          onTap: () {
                            _pomodoroController.selectTodo(todo.id);
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.terracotta.withValues(alpha: 0.12)
                                  : AppTheme.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.terracotta
                                    : AppTheme.border,
                                width: isSelected ? 1.4 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: ColorUtils.priorityColor(
                                      todo.priority,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        todo.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.sans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        [
                                          '${todo.completedPomodoros} ${todo.completedPomodoros == 1 ? 'session' : 'sessions'}',
                                          if (binder != null) binder.name,
                                          if (todo.attachments.isNotEmpty)
                                            '${todo.attachments.length} photo${todo.attachments.length == 1 ? '' : 's'}',
                                        ].join(' · '),
                                        style: AppTheme.sans(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_rounded,
                                    color: AppTheme.terracottaLight,
                                    size: 20,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAttachmentsSheet(TodoItem todo) {
    if (todo.attachments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No attachments linked to "${todo.title}".',
            style: AppTheme.sans(fontSize: 13, color: AppTheme.textPrimary),
          ),
          backgroundColor: AppTheme.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppTheme.border),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Task Attachments',
                  style: AppTheme.serifHeading(fontSize: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  todo.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sans(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: todo.attachments.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, index) {
                      final att = todo.attachments[index];
                      return GestureDetector(
                        onTap: () => PhotoUtils.openImageViewer(context, att),
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: FutureBuilder<AssetEntity?>(
                            future: AssetEntity.fromId(att.assetId),
                            builder: (context, snapshot) {
                              if (snapshot.hasData && snapshot.data != null) {
                                return AssetEntityImage(
                                  snapshot.data!,
                                  isOriginal: false,
                                  thumbnailSize: const ThumbnailSize.square(
                                    300,
                                  ),
                                  fit: BoxFit.cover,
                                );
                              }
                              return const Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  color: AppTheme.textTertiary,
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSprint = _pomodoroController.mode == PomodoroMode.sprint;
    final selectedTodo = _pomodoroController.selectedTodo;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 36).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header: Focus / Rest
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              isSprint ? 'Focus' : 'Rest',
                              style: AppTheme.serifHeading(fontSize: 28),
                            ),
                            if (_pomodoroController.completedSprints > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 14,
                                      color: _activeAccentLight,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_pomodoroController.completedSprints} ${_pomodoroController.completedSprints == 1 ? 'sprint' : 'sprints'}',
                                      style: AppTheme.sans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Mode toggle pill: 25m sprint | 5m break
                        _buildModeSwitcher(isSprint),

                        if (isSprint) ...[
                          const SizedBox(height: 16),
                          _buildTaskCard(selectedTodo),
                          if (selectedTodo != null) ...[
                            const SizedBox(height: 12),
                            Center(child: _buildAttachmentsPill(selectedTodo)),
                          ],
                        ],
                      ],
                    ),

                    // Circular Timer Ring
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: _buildTimerRing(),
                    ),

                    // Controls Row (Reset, Play/Pause, Skip)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildControlsRow(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildModeSwitcher(bool isSprint) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          _buildModeOption(
            label: '25m sprint',
            isSelected: isSprint,
            accentColor: AppTheme.terracotta,
            onTap: () => _pomodoroController.switchMode(PomodoroMode.sprint),
          ),
          const SizedBox(width: 4),
          _buildModeOption(
            label: '5m break',
            isSelected: !isSprint,
            accentColor: AppTheme.sage,
            onTap: () => _pomodoroController.switchMode(PomodoroMode.rest),
          ),
        ],
      ),
    );
  }

  Widget _buildModeOption({
    required String label,
    required bool isSelected,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? accentColor : Colors.transparent,
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTheme.sans(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(TodoItem? todo) {
    final isCompleted = todo?.isCompleted ?? false;
    final sessions = todo?.completedPomodoros ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: todo != null
                ? () => _pomodoroController.toggleSelectedTodoComplete()
                : _openTaskPickerSheet,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.sage
                    : AppTheme.surfaceElevated.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCompleted ? AppTheme.sage : AppTheme.border,
                  width: 1.4,
                ),
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.black,
                    )
                  : (todo == null
                        ? const Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: AppTheme.textTertiary,
                          )
                        : null),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo?.title ?? 'Free focus session',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      AppTheme.sans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: isCompleted
                            ? AppTheme.textTertiary
                            : AppTheme.textPrimary,
                      ).copyWith(
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  todo != null
                      ? '$sessions ${sessions == 1 ? 'session' : 'sessions'} completed'
                      : 'Tap change to link a task',
                  style: AppTheme.sans(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _openTaskPickerSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border),
              ),
              child: Text(
                'change',
                style: AppTheme.sans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentsPill(TodoItem todo) {
    final count = todo.attachments.length;
    final hasAttachments = count > 0;

    return GestureDetector(
      onTap: () => _openAttachmentsSheet(todo),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasAttachments
                ? AppTheme.terracotta.withValues(alpha: 0.45)
                : AppTheme.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.attach_file_rounded,
              size: 14,
              color: hasAttachments
                  ? AppTheme.terracottaLight
                  : AppTheme.textTertiary,
            ),
            const SizedBox(width: 6),
            Text(
              hasAttachments ? 'attachments ($count)' : 'attachments',
              style: AppTheme.sans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: hasAttachments
                    ? AppTheme.textPrimary
                    : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerRing() {
    final timeText = _pomodoroController.formatDuration(
      _pomodoroController.remaining,
    );

    return SizedBox(
      width: 244,
      height: 244,
      child: CustomPaint(
        painter: _TimerRingPainter(
          progress: _pomodoroController.progress,
          trackColor: AppTheme.border,
          progressColor: _activeAccent,
          fillColor: AppTheme.surface.withValues(alpha: 0.55),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                timeText,
                style:
                    AppTheme.sans(
                      fontSize: 50,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      letterSpacing: 1.0,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                _pomodoroController.statusLabel,
                style: AppTheme.overline(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _pomodoroController.isRunning
                      ? _activeAccentLight
                      : AppTheme.textSecondary,
                  letterSpacing: 1.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlsRow() {
    final isRunning = _pomodoroController.isRunning;
    final canReset = !_pomodoroController.isAtInitialState;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Reset button
        GestureDetector(
          onTap: canReset ? _pomodoroController.reset : null,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.border),
            ),
            child: Icon(
              Icons.refresh_rounded,
              size: 22,
              color: canReset ? AppTheme.textPrimary : AppTheme.textTertiary,
            ),
          ),
        ),
        const SizedBox(width: 28),

        // Play / Pause button
        GestureDetector(
          onTap: _pomodoroController.toggleStartPause,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: isRunning ? AppTheme.surfaceElevated : _activeAccent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isRunning ? _activeAccent : _activeAccentLight,
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: _activeAccent.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 34,
              color: isRunning ? _activeAccentLight : const Color(0xFF12100E),
            ),
          ),
        ),
        const SizedBox(width: 28),

        // Skip button
        GestureDetector(
          onTap: _pomodoroController.skip,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.border),
            ),
            child: const Icon(
              Icons.skip_next_rounded,
              size: 24,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final Color fillColor;

  const _TimerRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 7.5;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}
