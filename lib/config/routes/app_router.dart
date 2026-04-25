import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_app/di/injection_container.dart' as di;
import 'package:todo_app/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:todo_app/features/todo/presentation/bloc/todo_event.dart';
import 'package:todo_app/features/todo/presentation/pages/home_page.dart';
import 'package:todo_app/features/todo/presentation/pages/todo_detail_page.dart';

class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => BlocProvider(
          create: (_) => di.sl<TodoBloc>()..add(LoadTodosEvent()),
          child: const HomePage(),
        ),
      ),
      GoRoute(
        path: '/todo/:id',
        name: 'todoDetail',
        builder: (context, state) {
          final todoId = state.pathParameters['id']!;
          return BlocProvider.value(
            value: _getTodoBloc(context),
            child: TodoDetailPage(todoId: todoId),
          );
        },
      ),
    ],
  );

  static TodoBloc _getTodoBloc(BuildContext context) {
    try {
      return context.read<TodoBloc>();
    } catch (_) {
      return di.sl<TodoBloc>()..add(LoadTodosEvent());
    }
  }
}
