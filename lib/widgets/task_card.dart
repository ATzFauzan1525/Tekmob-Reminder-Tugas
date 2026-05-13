import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../utils/app_theme.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
  });

  Color get _priorityColor {
    switch (task.prioritas) {
      case Priority.rendah:
        return AppColors.success;
      case Priority.sedang:
        return AppColors.warning;
      case Priority.tinggi:
        return AppColors.highlight;
    }
  }

  bool get _isOverdue {
    return task.deadline.isBefore(DateTime.now()) && !task.isSelesai;
  }

  bool get _isDueSoon {
    final remaining = task.deadline.difference(DateTime.now());
    return remaining > Duration.zero &&
        remaining <= const Duration(days: 3) &&
        !task.isSelesai;
  }

  String get _dueSoonLabel {
    final remaining = task.deadline.difference(DateTime.now());
    if (remaining.inHours < 24) {
      return '${remaining.inHours} jam lagi';
    }
    if (remaining.inDays == 1) {
      return '1 hari lagi';
    }
    return '${remaining.inDays} hari lagi';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: task.isSelesai ? const Color(0xFFF9FAF9) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.isSelesai ? AppColors.border : AppColors.border,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Priority indicator bar
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color:
                      task.isSelesai
                          ? AppColors.border
                          : _priorityColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),

              // Checkbox
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GestureDetector(
                  onTap: onToggle,
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          task.isSelesai
                              ? AppColors.success
                              : Colors.transparent,
                      border: Border.all(
                        color:
                            task.isSelesai
                                ? AppColors.success
                                : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child:
                        task.isSelesai
                            ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            )
                            : null,
                  ),
                ),
              ),

              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 14, 4, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.judul,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color:
                              task.isSelesai
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                          decoration:
                              task.isSelesai
                                  ? TextDecoration.lineThrough
                                  : null,
                          decorationColor: AppColors.textSecondary,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (task.deskripsi.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          task.deskripsi,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color:
                                _isOverdue
                                    ? AppColors.danger
                                    : AppColors.textHint,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat(
                              'dd MMM yyyy, HH:mm',
                              'id_ID',
                            ).format(task.deadline),
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  _isOverdue
                                      ? AppColors.danger
                                      : AppColors.textHint,
                              fontWeight:
                                  _isOverdue
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                            ),
                          ),
                          if (_isOverdue) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.danger.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Terlambat',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ] else if (_isDueSoon) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _dueSoonLabel,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Arrow + priority badge
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            task.isSelesai
                                ? AppColors.chipUnselected
                                : _priorityColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        task.prioritasLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color:
                              task.isSelesai
                                  ? AppColors.textHint
                                  : _priorityColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textHint,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}