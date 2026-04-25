import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_app/core/utils/date_formatter.dart';
import 'package:todo_app/core/widgets/confirm_dialog.dart';
import 'package:todo_app/core/widgets/custom_button.dart';
import 'package:todo_app/core/widgets/custom_text_field.dart';
import 'package:todo_app/core/widgets/priority_badge.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_event.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_state.dart';

class TodoDetailPage extends StatefulWidget {
  final String todoId;

  const TodoDetailPage({super.key, required this.todoId});

  @override
  State<TodoDetailPage> createState() => _TodoDetailPageState();
}

class _TodoDetailPageState extends State<TodoDetailPage> {
  bool _isEditing = false;
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;
  late TodoPriority _priority;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _categoryController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _initEditFields(TodoEntity todo) {
    _titleController.text = todo.title;
    _descriptionController.text = todo.description;
    _categoryController.text = todo.category;
    _priority = todo.priority;
    _dueDate = todo.dueDate;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        if (state is! TodoLoaded) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task Details')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final todo = state.todos
            .where((t) => t.id == widget.todoId)
            .firstOrNull;

        if (todo == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task Details')),
            body: const Center(child: Text('Task not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(_isEditing ? 'Edit Task' : 'Task Details'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (_isEditing) {
                  setState(() => _isEditing = false);
                } else {
                  context.pop();
                }
              },
            ),
            actions: [
              if (!_isEditing) ...[
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    _initEditFields(todo);
                    setState(() => _isEditing = true);
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: theme.colorScheme.error),
                  onPressed: () => _confirmDelete(context, todo),
                ),
              ],
            ],
          ),
          body: _isEditing
              ? _buildEditView(context, todo)
              : _buildDetailView(context, todo),
        );
      },
    );
  }

  Widget _buildDetailView(BuildContext context, TodoEntity todo) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  todo.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    decoration:
                        todo.isCompleted ? TextDecoration.lineThrough : null,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PriorityBadge(priority: todo.priority),
            ],
          ),
          const SizedBox(height: 16),
          _DetailRow(
            icon: Icons.check_circle,
            label: 'Status',
            value: todo.isCompleted ? 'Completed' : 'Active',
            valueColor:
                todo.isCompleted ? Colors.green : theme.colorScheme.primary,
          ),
          _DetailRow(
            icon: Icons.folder_outlined,
            label: 'Category',
            value: todo.category,
          ),
          _DetailRow(
            icon: Icons.access_time,
            label: 'Created',
            value: DateFormatter.formatWithTime(todo.createdAt),
          ),
          if (todo.dueDate != null)
            _DetailRow(
              icon: Icons.event,
              label: 'Due Date',
              value: DateFormatter.format(todo.dueDate!),
            ),
          if (todo.description.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Description',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                todo.description,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: todo.isCompleted ? 'Mark as Active' : 'Mark as Completed',
              icon: todo.isCompleted
                  ? Icons.refresh
                  : Icons.check_circle_outline,
              onPressed: () {
                context.read<TodoBloc>().add(ToggleTodoEvent(todo.id));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditView(BuildContext context, TodoEntity todo) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            controller: _titleController,
            hintText: 'Task title',
            labelText: 'Title',
            prefixIcon: Icons.title,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a title';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _descriptionController,
            hintText: 'Add details...',
            labelText: 'Description',
            prefixIcon: Icons.notes,
            maxLines: 4,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _categoryController,
            hintText: 'Category',
            labelText: 'Category',
            prefixIcon: Icons.folder_outlined,
          ),
          const SizedBox(height: 16),
          Text(
            'Priority',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SegmentedButton<TodoPriority>(
            segments: const [
              ButtonSegment(
                value: TodoPriority.low,
                label: Text('Low'),
                icon: Icon(Icons.arrow_downward, size: 16),
              ),
              ButtonSegment(
                value: TodoPriority.medium,
                label: Text('Medium'),
                icon: Icon(Icons.remove, size: 16),
              ),
              ButtonSegment(
                value: TodoPriority.high,
                label: Text('High'),
                icon: Icon(Icons.arrow_upward, size: 16),
              ),
            ],
            selected: {_priority},
            onSelectionChanged: (selected) {
              setState(() => _priority = selected.first);
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickDueDate,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(
              _dueDate != null
                  ? 'Due: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                  : 'Set Due Date',
            ),
          ),
          if (_dueDate != null)
            TextButton(
              onPressed: () => setState(() => _dueDate = null),
              child: const Text('Remove Due Date'),
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Cancel',
                  type: ButtonType.outlined,
                  onPressed: () => setState(() => _isEditing = false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Save',
                  icon: Icons.save,
                  onPressed: () => _saveChanges(context, todo),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _saveChanges(BuildContext context, TodoEntity todo) {
    if (_titleController.text.trim().isEmpty) return;

    final updated = todo.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? 'General'
          : _categoryController.text.trim(),
      priority: _priority,
      dueDate: _dueDate,
    );

    context.read<TodoBloc>().add(UpdateTodoEvent(updated));
    setState(() => _isEditing = false);
  }

  Future<void> _confirmDelete(BuildContext context, TodoEntity todo) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Task',
      content: 'Are you sure you want to delete "${todo.title}"?',
      confirmText: 'Delete',
      confirmColor: Theme.of(context).colorScheme.error,
    );
    if (confirmed == true && context.mounted) {
      context.read<TodoBloc>().add(DeleteTodoEvent(todo.id));
      context.pop();
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
