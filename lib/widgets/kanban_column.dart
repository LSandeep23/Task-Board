import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import 'task_card.dart';

class KanbanColumn extends StatefulWidget {
  final TaskStatus status;
  final List<Task> tasks;
  final Function(Task) onTaskTap;
  final Function(String) onDelete;
  final Function(String) onToggleComplete;
  final Function(String, TaskStatus) onStatusChange;
  final VoidCallback onAddTask;

  const KanbanColumn({
    super.key,
    required this.status,
    required this.tasks,
    required this.onTaskTap,
    required this.onDelete,
    required this.onToggleComplete,
    required this.onStatusChange,
    required this.onAddTask,
  });

  @override
  State<KanbanColumn> createState() => _KanbanColumnState();
}

class _KanbanColumnState extends State<KanbanColumn> {
  bool _isDragTarget = false;

  Color get _statusColor => AppTheme.statusColor(widget.status.index);

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        setState(() => _isDragTarget = true);
        return true;
      },
      onLeave: (_) => setState(() => _isDragTarget = false),
      onAcceptWithDetails: (details) {
        setState(() => _isDragTarget = false);
        widget.onStatusChange(details.data, widget.status);
      },
      builder: (context, candidateData, rejectedData) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          decoration: BoxDecoration(
            color: _isDragTarget
                ? _statusColor.withValues(alpha: 0.05)
                : AppTheme.bgColumn,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isDragTarget
                  ? _statusColor.withValues(alpha: 0.4)
                  : AppTheme.border,
              width: _isDragTarget ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Column header
              _buildHeader(),

              // Task list — shrinkWrap so it works with unbounded height parents
              widget.tasks.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                      itemCount: widget.tasks.length,
                      itemBuilder: (context, index) {
                        final task = widget.tasks[index];
                        return Draggable<String>(
                          data: task.id,
                          feedback: Material(
                            color: Colors.transparent,
                            child: Opacity(
                              opacity: 0.85,
                              child: SizedBox(
                                width: 280,
                                child: TaskCard(
                                  task: task,
                                  onTap: () => widget.onTaskTap(task),
                                  onDelete: () => widget.onDelete(task.id),
                                  onToggleComplete: () =>
                                      widget.onToggleComplete(task.id),
                                  onStatusChange: (s) =>
                                      widget.onStatusChange(task.id, s),
                                ),
                              ),
                            ),
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.3,
                            child: TaskCard(
                              task: task,
                              onTap: () {},
                              onDelete: () {},
                              onToggleComplete: () {},
                              onStatusChange: (_) {},
                            ),
                          ),
                          child: TaskCard(
                            task: task,
                            onTap: () => widget.onTaskTap(task),
                            onDelete: () => widget.onDelete(task.id),
                            onToggleComplete: () =>
                                widget.onToggleComplete(task.id),
                            onStatusChange: (s) =>
                                widget.onStatusChange(task.id, s),
                          ),
                        );
                      },
                    ),

              // Add task button
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: _buildAddButton(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: _statusColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _statusColor.withValues(alpha: 0.5),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            widget.status.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${widget.tasks.length}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_rounded,
              size: 32,
              color: AppTheme.textMuted.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'Drop tasks here',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textMuted.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return InkWell(
      onTap: widget.onAddTask,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border, style: BorderStyle.solid),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, size: 14, color: _statusColor),
            const SizedBox(width: 6),
            Text(
              'Add task',
              style: TextStyle(
                fontSize: 12,
                color: _statusColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
