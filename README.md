# Todo App

A Flutter TO-DO application built with **Clean Architecture**, **Hive** for local storage, **GoRouter** for navigation, and fully **reusable components**.

## Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── config/
│   └── routes/          # GoRouter configuration
├── core/
│   ├── error/           # Failures & Exceptions
│   ├── theme/           # App theme (light & dark)
│   ├── usecases/        # Base UseCase contract
│   ├── utils/           # Utilities (date formatting)
│   └── widgets/         # Reusable widgets
├── di/                  # Dependency injection (GetIt)
├── features/
│   └── todo/
│       ├── data/
│       │   ├── datasources/   # Hive local data source
│       │   ├── models/        # TodoModel + TypeAdapter
│       │   └── repositories/  # Repository implementation
│       ├── domain/
│       │   ├── entities/      # TodoEntity
│       │   ├── repositories/  # Repository contract
│       │   └── usecases/      # Business logic use cases
│       └── presentation/
│           ├── bloc/          # TodoBloc (state management)
│           ├── pages/         # HomePage, TodoDetailPage
│           └── widgets/       # Feature-specific widgets
└── main.dart
```

## Features

- **Add** tasks with title, description, category, priority, and due date
- **Edit** existing tasks
- **Delete** tasks (swipe to dismiss or from detail page)
- **Toggle** task completion
- **Filter** tasks (All / Active / Completed)
- **Search** tasks by title, description, or category
- **Clear** all completed tasks
- **Priority** levels (Low, Medium, High) with color-coded badges
- **Due dates** with overdue indicators
- **Dark mode** support (follows system theme)

## Tech Stack

| Layer | Technology |
|-------|-----------|
| State Management | flutter_bloc |
| Local Storage | Hive |
| Navigation | GoRouter |
| Dependency Injection | GetIt |
| Functional Programming | dartz |

## Reusable Components

- `CustomTextField` — configurable text field with icons, validation, and callbacks
- `CustomButton` — supports filled, outlined, and text variants with loading state
- `EmptyStateWidget` — displays icon, title, subtitle, and optional action
- `ConfirmDialog` — reusable confirmation dialog with customizable colors
- `PriorityBadge` — color-coded priority indicator (compact or full)
- `TodoFilterBar` — filter tabs with animated count badges
- `TodoCard` — dismissible task card with checkbox, priority, and metadata

## Getting Started

```bash
flutter pub get
flutter run
```

## Running Analysis

```bash
flutter analyze
```
