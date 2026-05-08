import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/kanban_column.dart';
import '../widgets/stats_bar.dart';
import '../widgets/task_form_dialog.dart';

class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openTaskForm(
    TaskProvider provider, {
    Task? task,
    TaskStatus? initialStatus,
  }) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => TaskFormDialog(task: task, initialStatus: initialStatus),
    );

    if (result == null) return;

    final status = result['status'] as TaskStatus;
    if (task != null) {
      provider.updateTask(
        task.copyWith(
          title: result['title'] as String,
          description: result['description'] as String,
          priority: result['priority'] as TaskPriority,
          status: status,
          dueDate: result['dueDate'] as DateTime?,
          tags: result['tags'] as List<String>,
          clearDueDate: result['dueDate'] == null,
          isCompleted: status == TaskStatus.done,
        ),
      );
    } else {
      provider.addTask(
        title: result['title'] as String,
        description: result['description'] as String,
        priority: result['priority'] as TaskPriority,
        status: status,
        dueDate: result['dueDate'] as DateTime?,
        tags: result['tags'] as List<String>,
      );
    }
  }

  Future<void> _confirmDelete(TaskProvider provider, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTheme.border),
        ),
        title: const Text(
          'Delete Task',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this task? This action cannot be undone.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.overdue),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) provider.deleteTask(id);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            _buildTopNav(provider),
            StatsBar(provider: provider),
            Expanded(child: _buildKanbanBoard(provider)),
          ],
        );
      },
    );
  }

  Widget _buildTopNav(TaskProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final logo = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.accent, AppTheme.accentLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.dashboard_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'TaskBoard',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        );

        final search = SizedBox(
          height: 40,
          width: compact ? double.infinity : 380,
          child: TextField(
            controller: _searchController,
            onChanged: provider.setSearch,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              hintStyle: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 16,
                color: AppTheme.textMuted,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearch('');
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: AppTheme.textMuted,
                      ),
                    )
                  : null,
              filled: true,
              fillColor: AppTheme.bgCard,
              border: _inputBorder(AppTheme.border),
              enabledBorder: _inputBorder(AppTheme.border),
              focusedBorder: _inputBorder(AppTheme.accent, width: 1.5),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        );

        final actions = Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _buildPriorityFilter(provider),
            _toolbarIconButton(
              icon: Icons.restore_rounded,
              tooltip: 'Restore sample tasks',
              onPressed: provider.restoreSamples,
            ),
            _toolbarIconButton(
              icon: Icons.cleaning_services_rounded,
              tooltip: 'Clear completed tasks',
              onPressed:
                  provider.completedCount == 0 ? null : provider.clearCompleted,
            ),
            ElevatedButton.icon(
              onPressed: () => _openTaskForm(context.read<TaskProvider>()),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text(
                'New Task',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        );

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 24,
            vertical: 12,
          ),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppTheme.border)),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    logo,
                    const SizedBox(height: 12),
                    actions,
                    const SizedBox(height: 12),
                    search,
                  ],
                )
              : Row(
                  children: [
                    logo,
                    const SizedBox(width: 24),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: search,
                      ),
                    ),
                    const SizedBox(width: 12),
                    actions,
                  ],
                ),
        );
      },
    );
  }

  OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _toolbarIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton.filledTonal(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        style: IconButton.styleFrom(
          backgroundColor: AppTheme.bgCard,
          foregroundColor: AppTheme.textSecondary,
          disabledBackgroundColor: AppTheme.bgColumn,
          disabledForegroundColor: AppTheme.textMuted,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildPriorityFilter(TaskProvider provider) {
    return PopupMenuButton<TaskPriority?>(
      tooltip: 'Filter by priority',
      color: AppTheme.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppTheme.border),
      ),
      onSelected: provider.setFilterPriority,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: provider.filterPriority != null
              ? AppTheme.accent.withValues(alpha: 0.15)
              : AppTheme.bgCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: provider.filterPriority != null
                ? AppTheme.accent.withValues(alpha: 0.4)
                : AppTheme.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_list_rounded,
              size: 15,
              color: provider.filterPriority != null
                  ? AppTheme.accent
                  : AppTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              provider.filterPriority?.label ?? 'Filter',
              style: TextStyle(
                fontSize: 12,
                color: provider.filterPriority != null
                    ? AppTheme.accent
                    : AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (_) => [
        const PopupMenuItem<TaskPriority?>(
          value: null,
          child: Text(
            'All Priorities',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ),
        const PopupMenuDivider(),
        ...TaskPriority.values.map((priority) {
          final color = AppTheme.priorityColor(priority.index);
          return PopupMenuItem<TaskPriority?>(
            value: priority,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  priority.label,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildKanbanBoard(TaskProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 900;
        final columns = TaskStatus.values.map((status) {
          final tasks = provider.getTasksByStatus(status);
          return SizedBox(
            width: compact ? 300 : null,
            child: KanbanColumn(
              status: status,
              tasks: tasks,
              onTaskTap: (task) => _openTaskForm(provider, task: task),
              onDelete: (id) => _confirmDelete(provider, id),
              onToggleComplete: provider.toggleComplete,
              onStatusChange: provider.moveTask,
              onAddTask: () => _openTaskForm(provider, initialStatus: status),
            ),
          );
        }).toList();

        if (compact) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final column in columns) ...[
                    column,
                    const SizedBox(width: 12),
                  ],
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final column in columns)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: column,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
