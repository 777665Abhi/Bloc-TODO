# Todo App with BLoC State Management

A Flutter application demonstrating clean architecture and BLoC (Business Logic Component) state management pattern for managing todo items.

## 🏗️ Architecture Overview

This project follows the **BLoC pattern** for state management, which provides a clear separation of concerns and makes the app more testable and maintainable.

### Key Components

- **BLoC**: Business Logic Component that manages state and handles events
- **Events**: User actions that trigger state changes
- **States**: Immutable representations of the app's state
- **UI**: Reactive widgets that listen to state changes

## 📁 Project Structure

```
lib/
├── bloc/
│   ├── todo_bloc.dart      # Main BLoC class
│   ├── todo_event.dart     # Event definitions
│   └── todo_state.dart     # State definitions
├── models/
│   └── todo.dart           # Todo data model
├── screens/
│   ├── splash_screen.dart  # App splash screen
│   ├── todo_list_screen.dart # Main todo list
│   └── add_todo_screen.dart  # Add new todo
└── main.dart               # App entry point with BLoC provider
```

## 🔧 BLoC Implementation

### 1. State Management Setup

The BLoC is provided at the app level in `main.dart`:

```dart
BlocProvider(
  create: (context) => TodoBloc()..add(const LoadTodos()),
  child: MaterialApp(
    // ... app configuration
  ),
)
```

**Why at app level?**
- Ensures the BLoC is available to all screens
- Maintains state consistency across navigation
- Prevents `ProviderNotFoundException` errors
- Follows Flutter BLoC best practices

### 2. Event Definition (`todo_event.dart`)

Events represent user actions and system triggers:

```dart
abstract class TodoEvent extends Equatable {
  const TodoEvent();
}

class LoadTodos extends TodoEvent {
  const LoadTodos();
  
  @override
  List<Object?> get props => [];
}

class AddTodo extends TodoEvent {
  final String title;
  final String description;
  
  const AddTodo({
    required this.title,
    required this.description,
  });
  
  @override
  List<Object?> get props => [title, description];
}

class ToggleTodo extends TodoEvent {
  final String id;
  
  const ToggleTodo({required this.id});
  
  @override
  List<Object?> get props => [id];
}

class DeleteTodo extends TodoEvent {
  final String id;
  
  const DeleteTodo({required this.id});
  
  @override
  List<Object?> get props => [id];
}

class UpdateTodo extends TodoEvent {
  final Todo todo;
  
  const UpdateTodo({required this.todo});
  
  @override
  List<Object?> get props => [todo];
}
```

### 3. State Definition (`todo_state.dart`)

States represent the current condition of the app:

```dart
abstract class TodoState extends Equatable {
  const TodoState();
}

class TodoInitial extends TodoState {
  const TodoInitial();
  
  @override
  List<Object?> get props => [];
}

class TodoLoading extends TodoState {
  const TodoLoading();
  
  @override
  List<Object?> get props => [];
}

class TodoLoaded extends TodoState {
  final List<Todo> todos;
  
  const TodoLoaded({required this.todos});
  
  @override
  List<Object?> get props => [todos];
}

class TodoError extends TodoState {
  final String message;
  
  const TodoError({required this.message});
  
  @override
  List<Object?> get props => [message];
}
```

### 4. BLoC Implementation (`todo_bloc.dart`)

The BLoC handles business logic and state transitions:

```dart
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final List<Todo> _todos = [];
  final Uuid _uuid = const Uuid();

  TodoBloc() : super(const TodoInitial()) {
    // Register event handlers
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<UpdateTodo>(_onUpdateTodo);
    on<DeleteTodo>(_onDeleteTodo);
    on<ToggleTodo>(_onToggleTodo);
  }

  void _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) {
    emit(const TodoLoading());
    try {
      emit(TodoLoaded(todos: List.from(_todos)));
    } catch (e) {
      emit(TodoError(message: 'Failed to load todos: $e'));
    }
  }

  void _onAddTodo(AddTodo event, Emitter<TodoState> emit) {
    try {
      final todo = Todo(
        id: _uuid.v4(),
        title: event.title,
        description: event.description,
        isCompleted: false,
        createdAt: DateTime.now(),
      );
      
      _todos.add(todo);
      emit(TodoLoaded(todos: List.from(_todos)));
    } catch (e) {
      emit(TodoError(message: 'Failed to add todo: $e'));
    }
  }

  // ... other event handlers
}
```

## 🎯 Key Features

### 1. Reactive UI Updates

The UI automatically updates when the state changes:

```dart
BlocBuilder<TodoBloc, TodoState>(
  builder: (context, state) {
    if (state is TodoLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (state is TodoError) {
      return Center(child: Text('Error: ${state.message}'));
    } else if (state is TodoLoaded) {
      return ListView.builder(
        itemCount: state.todos.length,
        itemBuilder: (context, index) {
          final todo = state.todos[index];
          return TodoItem(todo: todo);
        },
      );
    }
    return const Center(child: Text('Something went wrong'));
  },
)
```

### 2. Event Dispatching

User actions trigger events:

```dart
// Add a new todo
context.read<TodoBloc>().add(
  AddTodo(
    title: _titleController.text.trim(),
    description: _descriptionController.text.trim(),
  ),
);

// Toggle todo completion
context.read<TodoBloc>().add(ToggleTodo(id: todo.id));

// Delete a todo
context.read<TodoBloc>().add(DeleteTodo(id: todo.id));
```

### 3. Error Handling

The BLoC handles errors gracefully:

```dart
void _onAddTodo(AddTodo event, Emitter<TodoState> emit) {
  try {
    // Business logic here
    emit(TodoLoaded(todos: List.from(_todos)));
  } catch (e) {
    emit(TodoError(message: 'Failed to add todo: $e'));
  }
}
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.4.3)
- Dart SDK
- Android Studio / VS Code

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd bloc_setup
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## 📦 Dependencies

Key packages used in this project:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^8.1.3    # BLoC state management
  bloc: ^8.1.2            # Core BLoC library
  equatable: ^2.0.5       # Value equality for states/events
  uuid: ^4.2.1            # Unique ID generation
  cupertino_icons: ^1.0.6 # iOS-style icons
```

## 🧪 Testing

The BLoC pattern makes testing straightforward:

```dart
void main() {
  group('TodoBloc', () {
    late TodoBloc todoBloc;

    setUp(() {
      todoBloc = TodoBloc();
    });

    test('initial state is TodoInitial', () {
      expect(todoBloc.state, equals(const TodoInitial()));
    });

    test('emits TodoLoaded when LoadTodos is added', () {
      // Arrange
      const expectedState = TodoLoaded(todos: []);
      
      // Act & Assert
      expectLater(
        todoBloc.stream,
        emitsInOrder([const TodoLoading(), expectedState]),
      );
      
      todoBloc.add(const LoadTodos());
    });
  });
}
```

## 🎨 UI Features

- **Splash Screen**: Animated welcome screen with smooth transitions
- **Todo List**: Clean, Material Design 3 interface
- **Add Todo**: Form validation and user feedback
- **Interactive Elements**: Checkboxes, delete buttons, and floating action button
- **Responsive Design**: Adapts to different screen sizes
- **Error Handling**: User-friendly error messages and retry options

## 🔄 State Flow

1. **App Launch**: `TodoBloc` is created and `LoadTodos` event is dispatched
2. **Loading**: `TodoLoading` state is emitted, showing loading indicator
3. **Loaded**: `TodoLoaded` state with empty list is emitted
4. **User Actions**: Events are dispatched based on user interactions
5. **State Updates**: BLoC processes events and emits new states
6. **UI Updates**: Widgets rebuild automatically based on new states

## 🏆 Benefits of BLoC Pattern

- **Separation of Concerns**: Business logic is separated from UI
- **Testability**: Easy to unit test business logic
- **Predictability**: State changes are explicit and traceable
- **Reusability**: BLoCs can be reused across different UI implementations
- **Debugging**: Clear event/state flow makes debugging easier
- **Scalability**: Pattern scales well for complex applications

## 📚 Additional Resources

- [BLoC Documentation](https://bloclibrary.dev/)
- [Flutter BLoC Package](https://pub.dev/packages/flutter_bloc)
- [State Management in Flutter](https://docs.flutter.dev/development/data-and-backend/state-mgmt)
- [Clean Architecture Principles](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.