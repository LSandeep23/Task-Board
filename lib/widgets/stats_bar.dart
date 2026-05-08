import 'package:flutter/material.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class StatsBar extends StatelessWidget {
  final TaskProvider provider;

  const StatsBar({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final counts = provider.taskCounts;
    final progress = provider.overallProgress;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final counters = TaskStatus.values
            .map(
              (status) =>
                  _StatusStat(status: status, count: counts[status] ?? 0),
            )
            .toList();

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 24,
            vertical: 14,
          ),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppTheme.border)),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProgressSummary(provider: provider, progress: progress),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 14,
                      runSpacing: 12,
                      children: [
                        ...counters,
                        if (provider.overdueCount > 0)
                          _OverdueChip(count: provider.overdueCount),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _ProgressSummary(
                        provider: provider,
                        progress: progress,
                      ),
                    ),
                    const SizedBox(width: 32),
                    ...counters,
                    if (provider.overdueCount > 0) ...[
                      const SizedBox(width: 16),
                      _OverdueChip(count: provider.overdueCount),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  final TaskProvider provider;
  final double progress;

  const _ProgressSummary({required this.provider, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Overall Progress',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              '${(progress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '${provider.completedCount}/${provider.totalCount} tasks',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ProgressBar(value: progress),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double value;

  const _ProgressBar({required this.value});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: 6,
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              width: constraints.maxWidth * value,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.accent, AppTheme.accentLight],
                ),
                borderRadius: BorderRadius.circular(3),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accent.withValues(alpha: 0.4),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusStat extends StatelessWidget {
  final TaskStatus status;
  final int count;

  const _StatusStat({required this.status, required this.count});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.statusColor(status.index);
    return SizedBox(
      width: 76,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            status.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverdueChip extends StatelessWidget {
  final int count;

  const _OverdueChip({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.overdue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.overdue.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 13,
            color: AppTheme.overdue,
          ),
          const SizedBox(width: 5),
          Text(
            '$count overdue',
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.overdue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
