import 'package:flutter/material.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';

class TodoFilterBar extends StatelessWidget {
  final TodoFilter currentFilter;
  final int allCount;
  final int activeCount;
  final int completedCount;
  final ValueChanged<TodoFilter> onFilterChanged;

  const TodoFilterBar({
    super.key,
    required this.currentFilter,
    required this.allCount,
    required this.activeCount,
    required this.completedCount,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _FilterChip(
            label: 'All',
            count: allCount,
            isSelected: currentFilter == TodoFilter.all,
            onTap: () => onFilterChanged(TodoFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Active',
            count: activeCount,
            isSelected: currentFilter == TodoFilter.active,
            onTap: () => onFilterChanged(TodoFilter.active),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Done',
            count: completedCount,
            isSelected: currentFilter == TodoFilter.completed,
            onTap: () => onFilterChanged(TodoFilter.completed),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.3)
                    : theme.colorScheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : theme.colorScheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
