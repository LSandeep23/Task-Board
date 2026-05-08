import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onToggleComplete;
  final Function(TaskStatus) onStatusChange;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDelete,
    required this.onToggleComplete,
    required this.onStatusChange,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isOverdue {
    if (widget.task.dueDate == null || widget.task.isCompleted) return false;
    return widget.task.dueDate!.isBefore(DateTime.now());
  }

  bool get _isDueSoon {
    if (widget.task.dueDate == null || widget.task.isCompleted) return false;
    final diff = widget.task.dueDate!.difference(DateTime.now()).inHours;
    return diff >= 0 && diff <= 24;
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = AppTheme.priorityColor(widget.task.priority.index);
    final t = widget.task;

    return ScaleTransition(
      scale: _scaleAnim,
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _hovered = true);
          _controller.forward();
        },
        onExit: (_) {
          setState(() => _hovered = false);
          _controller.reverse();
        },
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: _hovered ? AppTheme.bgCardHover : AppTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(color: priorityColor, width: 3),
                top: BorderSide(
                  color: _hovered ? AppTheme.borderLight : AppTheme.border,
                  width: 1,
                ),
                right: BorderSide(
                  color: _hovered ? AppTheme.borderLight : AppTheme.border,
                  width: 1,
                ),
                bottom: BorderSide(
                  color: _hovered ? AppTheme.borderLight : AppTheme.border,
                  width: 1,
                ),
              ),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: priorityColor.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: t.isCompleted
                                ? AppTheme.textMuted
                                : AppTheme.textPrimary,
                            decoration: t.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: AppTheme.textMuted,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityBadge(priorityColor),
                    ],
                  ),

                  if (t.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      t.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  if (t.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: t.tags.map((tag) => _buildTag(tag)).toList(),
                    ),
                  ],

                  const SizedBox(height: 10),
                  const Divider(color: AppTheme.border, height: 1),
                  const SizedBox(height: 10),

                  // Footer
                  Row(
                    children: [
                      if (t.dueDate != null) _buildDueDateChip(),
                      const Spacer(),
                      _buildActionButtons(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        widget.task.priority.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildTag(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border:
            Border.all(color: AppTheme.accent.withValues(alpha: 0.2), width: 1),
      ),
      child: Text(
        '#$tag',
        style: const TextStyle(
          fontSize: 10,
          color: AppTheme.accentLight,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildDueDateChip() {
    final color = _isOverdue
        ? AppTheme.overdue
        : _isDueSoon
            ? AppTheme.priorityHigh
            : AppTheme.textMuted;

    final label = _isOverdue
        ? 'Overdue'
        : DateFormat('MMM d').format(widget.task.dueDate!);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          _isOverdue ? Icons.warning_rounded : Icons.schedule_rounded,
          size: 12,
          color: color,
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: _isOverdue ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _iconBtn(
          widget.task.isCompleted
              ? Icons.check_circle_rounded
              : Icons.check_circle_outline_rounded,
          widget.task.isCompleted ? AppTheme.statusDone : AppTheme.textMuted,
          widget.onToggleComplete,
          tooltip:
              widget.task.isCompleted ? 'Mark incomplete' : 'Mark complete',
        ),
        const SizedBox(width: 4),
        _iconBtn(
          Icons.edit_rounded,
          AppTheme.textMuted,
          widget.onTap,
          tooltip: 'Edit task',
        ),
        const SizedBox(width: 4),
        _iconBtn(
          Icons.delete_outline_rounded,
          AppTheme.textMuted,
          widget.onDelete,
          tooltip: 'Delete task',
          hoverColor: AppTheme.overdue,
        ),
      ],
    );
  }

  Widget _iconBtn(
    IconData icon,
    Color color,
    VoidCallback onTap, {
    String? tooltip,
    Color? hoverColor,
  }) {
    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}
