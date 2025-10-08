import 'package:bloc/bloc.dart';
import 'package:uuid/uuid.dart';
import 'todo_event.dart';
import 'todo_state.dart';
import '../models/todo.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final List<Todo> _todos = [];
  final Uuid _uuid = const Uuid();

  TodoBloc() : super(const TodoInitial()) {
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

  void _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) {
    try {
      final index = _todos.indexWhere((todo) => todo.id == event.todo.id);
      if (index != -1) {
        _todos[index] = event.todo;
        emit(TodoLoaded(todos: List.from(_todos)));
      }
    } catch (e) {
      emit(TodoError(message: 'Failed to update todo: $e'));
    }
  }

  void _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) {
    try {
      _todos.removeWhere((todo) => todo.id == event.id);
      emit(TodoLoaded(todos: List.from(_todos)));
    } catch (e) {
      emit(TodoError(message: 'Failed to delete todo: $e'));
    }
  }

  void _onToggleTodo(ToggleTodo event, Emitter<TodoState> emit) {
    try {
      final index = _todos.indexWhere((todo) => todo.id == event.id);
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
}

