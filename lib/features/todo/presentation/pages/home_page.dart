import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_app/core/widgets/confirm_dialog.dart';
import 'package:todo_app/core/widgets/custom_text_field.dart';
import 'package:todo_app/core/widgets/empty_state_widget.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_event.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_state.dart';
import 'package:todo_app/features/todo/presentation/widgets/add_todo_sheet.dart';
import 'package:todo_app/features/todo/presentation/widgets/todo_card.dart';
import 'package:todo_app/features/todo/presentation/widgets/todo_filter_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? CustomTextField(
                controller: _searchController,
                hintText: 'Search tasks...',
                autofocus: true,
                onChanged: (query) {
                  context.read<TodoBloc>().add(SearchTodosEvent(query));
                },
              )
            : const Text('My Tasks'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  context.read<TodoBloc>().add(const SearchTodosEvent(''));
                }
              });
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'clear_completed',
                child: Row(
                  children: [
                    Icon(Icons.cleaning_services, size: 20),
                    SizedBox(width: 8),
                    Text('Clear completed'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TodoError) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              title: 'Something went wrong',
              subtitle: state.message,
              action: TextButton(
                onPressed: () =>
                    context.read<TodoBloc>().add(LoadTodosEvent()),
                child: const Text('Retry'),
              ),
            );
          }

          if (state is TodoLoaded) {
            return Column(
              children: [
                TodoFilterBar(
                  currentFilter: state.currentFilter,
                  allCount: state.todos.length,
                  activeCount: state.activeCount,
                  completedCount: state.completedCount,
                  onFilterChanged: (filter) {
                    context.read<TodoBloc>().add(FilterTodosEvent(filter));
                  },
                ),
                Expanded(
                  child: state.filteredTodos.isEmpty
                      ? _buildEmptyState(state)
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: state.filteredTodos.length,
                          itemBuilder: (context, index) {
                            final todo = state.filteredTodos[index];
                            return TodoCard(
                              todo: todo,
                              onToggle: () => context
                                  .read<TodoBloc>()
                                  .add(ToggleTodoEvent(todo.id)),
                              onTap: () => context.push(
                                '/todo/${todo.id}',
                              ),
                              onDelete: () => context
                                  .read<TodoBloc>()
                                  .add(DeleteTodoEvent(todo.id)),
                            );
                          },
                        ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AddTodoSheet.show(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(TodoLoaded state) {
    if (state.searchQuery.isNotEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search_off,
        title: 'No results found',
        subtitle: 'Try a different search term',
      );
    }

    switch (state.currentFilter) {
      case TodoFilter.active:
        return const EmptyStateWidget(
          icon: Icons.check_circle_outline,
          title: 'All tasks completed!',
          subtitle: 'Great job, everything is done',
        );
      case TodoFilter.completed:
        return const EmptyStateWidget(
          icon: Icons.pending_actions,
          title: 'No completed tasks',
          subtitle: 'Complete some tasks to see them here',
        );
      case TodoFilter.all:
        return const EmptyStateWidget(
          icon: Icons.task_alt,
          title: 'No tasks yet',
          subtitle: 'Tap + to add your first task',
        );
    }
  }

  Future<void> _handleMenuAction(BuildContext context, String action) async {
    switch (action) {
      case 'clear_completed':
        final confirmed = await ConfirmDialog.show(
          context,
          title: 'Clear Completed',
          content:
              'Are you sure you want to delete all completed tasks? This cannot be undone.',
          confirmText: 'Delete',
          confirmColor: Theme.of(context).colorScheme.error,
        );
        if (confirmed == true && context.mounted) {
          context.read<TodoBloc>().add(DeleteCompletedTodosEvent());
        }
    }
  }
}
