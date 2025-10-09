import 'package:bloc/bloc.dart';
import 'package:uuid/uuid.dart';
import 'todo_state.dart';
import '../models/todo.dart';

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

  /// Update an existing todo
  void updateTodo(Todo todo) {
    try {
      final index = _todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        _todos[index] = todo;
        emit(TodoLoaded(todos: List.from(_todos)));
      }
    } catch (e) {
      emit(TodoError(message: 'Failed to update todo: $e'));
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

  /// Get the current list of todos
  List<Todo> get todos => List.from(_todos);

  /// Get completed todos count
  int get completedTodosCount => _todos.where((todo) => todo.isCompleted).length;

  /// Get pending todos count
  int get pendingTodosCount => _todos.where((todo) => !todo.isCompleted).length;
}

