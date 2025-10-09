# Todo App with Cubit & BLoC State Management

A Flutter application demonstrating clean architecture and state management patterns using both **Cubit** and **BLoC** for managing todo items. This project showcases the differences between these two approaches and their implementation.

## 🎯 Current Implementation: Cubit

The current branch (`cubit_implementation`) uses **Cubit** for state management, which provides a simpler API compared to BLoC.

## 🏗️ Cubit Architecture Overview

**Cubit** is a subset of BLoC that uses direct method calls instead of events, making it easier to understand and implement while maintaining the same reactive benefits.

### Key Components

- **Cubit**: Business Logic Component that manages state through direct method calls
- **Methods**: Direct function calls that trigger state changes
- **States**: Immutable representations of the app's state
- **UI**: Reactive widgets that listen to state changes

## 📁 Cubit Project Structure

```
lib/
├── cubit/
│   ├── todo_cubit.dart      # Main Cubit class
│   └── todo_state.dart      # State definitions
├── models/
│   └── todo.dart           # Todo data model
├── screens/
│   ├── splash_screen.dart  # App splash screen
│   ├── todo_list_screen.dart # Main todo list
│   └── add_todo_screen.dart  # Add new todo
└── main.dart               # App entry point with Cubit provider
```

## 🔧 Cubit Implementation

### 1. State Management Setup

The Cubit is provided at the app level in `main.dart`:

```dart
BlocProvider(
  create: (context) => TodoCubit()..loadTodos(),
  child: MaterialApp(
    // ... app configuration
  ),
)
```

**Why at app level?**
- Ensures the Cubit is available to all screens
- Maintains state consistency across navigation
- Prevents `ProviderNotFoundException` errors
- Follows Flutter Cubit best practices

### 2. Cubit Definition (`todo_cubit.dart`)

The Cubit handles business logic through direct method calls:

```dart
class TodoCubit extends Cubit<TodoState> {
  final List<Todo> _todos = [];
  final Uuid _uuid = const Uuid();

  TodoCubit() : super(const TodoInitial());

  /// Load all todos
  void loadTodos() {
    emit(const TodoLoading());
    try {
      emit(TodoLoaded(todos: List.from(_todos)));
    } catch (e) {
      emit(TodoError(message: 'Failed to load todos: $e'));
    }
  }

  /// Add a new todo
  void addTodo({
    required String title,
    required String description,
  }) {
    emit(const TodoLoading());
    try {
      final todo = Todo(
        id: _uuid.v4(),
        title: title,
        description: description,
        isCompleted: false,
        createdAt: DateTime.now(),
      );
      
      _todos.add(todo);
      emit(TodoLoaded(todos: List.from(_todos)));
    } catch (e) {
      emit(TodoError(message: 'Failed to add todo: $e'));
    }
  }

  /// Toggle todo completion status
  void toggleTodo(String id) {
    try {
      final index = _todos.indexWhere((todo) => todo.id == id);
      if (index != -1) {
        final todo = _todos[index];
        final updatedTodo = todo.copyWith(
          isCompleted: !todo.isCompleted,
          completedAt: !todo.isCompleted ? DateTime.now() : null,
        );
        _todos[index] = updatedTodo;
        emit(TodoLoaded(todos: List.from(_todos)));
      }
    } catch (e) {
      emit(TodoError(message: 'Failed to toggle todo: $e'));
    }
  }

  /// Delete a todo by ID
  void deleteTodo(String id) {
    try {
      _todos.removeWhere((todo) => todo.id == id);
      emit(TodoLoaded(todos: List.from(_todos)));
    } catch (e) {
      emit(TodoError(message: 'Failed to delete todo: $e'));
    }
  }

  /// Get the current list of todos
  List<Todo> get todos => List.from(_todos);

  /// Get completed todos count
  int get completedTodosCount => _todos.where((todo) => todo.isCompleted).length;

  /// Get pending todos count
  int get pendingTodosCount => _todos.where((todo) => !todo.isCompleted).length;
}
```

### 3. State Definition (`todo_state.dart`)

States remain the same as BLoC implementation:

```dart
abstract class TodoState extends Equatable {
  const TodoState();
}

class TodoInitial extends TodoState {
  const TodoInitial();
}

class TodoLoading extends TodoState {
  const TodoLoading();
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

## 🎯 Key Cubit Features

### 1. Direct Method Calls

Unlike BLoC, Cubit uses direct method calls instead of events:

```dart
// Cubit approach - Direct method calls
context.read<TodoCubit>().addTodo(
  title: 'New Todo',
  description: 'Todo description',
);

context.read<TodoCubit>().toggleTodo(todoId);
context.read<TodoCubit>().deleteTodo(todoId);
```

### 2. Reactive UI Updates

The UI automatically updates when the state changes:

```dart
BlocBuilder<TodoCubit, TodoState>(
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

### 3. Error Handling

The Cubit handles errors gracefully:

```dart
void addTodo({
  required String title,
  required String description,
}) {
  emit(const TodoLoading());
  try {
    // Business logic here
    emit(TodoLoaded(todos: List.from(_todos)));
  } catch (e) {
    emit(TodoError(message: 'Failed to add todo: $e'));
  }
}
```

## 🧪 Cubit Testing

Cubit testing is straightforward with the `bloc_test` package:

```dart
void main() {
  group('TodoCubit', () {
    late TodoCubit todoCubit;

    setUp(() {
      todoCubit = TodoCubit();
    });

    tearDown(() {
      todoCubit.close();
    });

    test('initial state is TodoInitial', () {
      expect(todoCubit.state, equals(const TodoInitial()));
    });

    blocTest<TodoCubit, TodoState>(
      'emits [TodoLoading, TodoLoaded] when loadTodos is called',
      build: () => todoCubit,
      act: (cubit) => cubit.loadTodos(),
      expect: () => [
        const TodoLoading(),
        const TodoLoaded(todos: []),
      ],
    );

    blocTest<TodoCubit, TodoState>(
      'emits [TodoLoading, TodoLoaded] with new todo when addTodo is called',
      build: () => todoCubit,
      act: (cubit) => cubit.addTodo(
        title: 'Test Todo',
        description: 'Test Description',
      ),
      expect: () => [
        const TodoLoading(),
        isA<TodoLoaded>().having(
          (state) => state.todos.length,
          'todos length',
          1,
        ),
      ],
    );
  });
}
```

## 🏆 Cubit vs BLoC Comparison

| Feature | Cubit | BLoC |
|---------|-------|------|
| **API Complexity** | Simple - Direct method calls | Complex - Events and handlers |
| **Learning Curve** | Easier to learn | Steeper learning curve |
| **Code Boilerplate** | Less boilerplate | More boilerplate |
| **Event Tracking** | No event tracking | Full event tracking |
| **Testing** | Easier to test | More complex testing |
| **Use Case** | Simple state management | Complex business logic |
| **Performance** | Slightly better | Slightly more overhead |

## 🔄 Cubit State Flow

1. **App Launch**: `TodoCubit` is created and `loadTodos()` method is called
2. **Loading**: `TodoLoading` state is emitted, showing loading indicator
3. **Loaded**: `TodoLoaded` state with empty list is emitted
4. **User Actions**: Direct method calls based on user interactions
5. **State Updates**: Cubit processes methods and emits new states
6. **UI Updates**: Widgets rebuild automatically based on new states

## 🎨 UI Features (Cubit Implementation)

- **Splash Screen**: Animated welcome screen with smooth transitions
- **Todo List**: Clean, Material Design 3 interface
- **Add Todo**: Form validation and user feedback
- **Interactive Elements**: Checkboxes, delete buttons, and floating action button
- **Responsive Design**: Adapts to different screen sizes
- **Error Handling**: User-friendly error messages and retry options

---

## 📚 BLoC Implementation (Master Branch)

The master branch contains the **BLoC pattern** implementation for comparison. Below is the documentation for the BLoC approach:

## 📁 BLoC Project Structure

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

2. Choose your implementation:
```bash
# For Cubit implementation (current branch)
git checkout cubit_implementation

# For BLoC implementation
git checkout master
```

3. Install dependencies:
```bash
flutter pub get
```

4. Run the app:
```bash
flutter run
```

### Branch Overview

- **`cubit_implementation`**: Current branch with Cubit state management
- **`master`**: BLoC state management implementation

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

## 🏆 Benefits of State Management Patterns

### Cubit Benefits
- **Simplicity**: Easier to understand and implement
- **Less Boilerplate**: Direct method calls reduce code complexity
- **Faster Development**: Quicker to implement for simple use cases
- **Better Performance**: Slightly less overhead than BLoC
- **Easier Testing**: Simpler test setup and execution

### BLoC Benefits
- **Event Tracking**: Full traceability of user actions
- **Complex Logic**: Better suited for complex business logic
- **Separation of Concerns**: Clear separation between events and states
- **Reusability**: BLoCs can be reused across different UI implementations
- **Debugging**: Clear event/state flow makes debugging easier
- **Scalability**: Pattern scales well for complex applications

### Common Benefits (Both Patterns)
- **Separation of Concerns**: Business logic is separated from UI
- **Testability**: Easy to unit test business logic
- **Predictability**: State changes are explicit and traceable
- **Reactive UI**: Automatic UI updates based on state changes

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