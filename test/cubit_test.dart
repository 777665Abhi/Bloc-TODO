import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:bloc_setup/cubit/todo_cubit.dart';
import 'package:bloc_setup/cubit/todo_state.dart';
import 'package:bloc_setup/models/todo.dart';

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
        ).having(
          (state) => state.todos.first.title,
          'first todo title',
          'Test Todo',
        ),
      ],
    );

    blocTest<TodoCubit, TodoState>(
      'emits [TodoLoading, TodoLoaded] with toggled todo when toggleTodo is called',
      build: () => todoCubit,
      act: (cubit) {
        // First add a todo, then toggle it
        cubit.addTodo(title: 'Test Todo', description: 'Test Description');
        cubit.toggleTodo(cubit.todos.first.id);
      },
      expect: () => [
        // First addTodo emits
        const TodoLoading(),
        isA<TodoLoaded>().having(
          (state) => state.todos.length,
          'todos length',
          1,
        ),
        // Then toggleTodo emits
        isA<TodoLoaded>().having(
          (state) => state.todos.first.isCompleted,
          'first todo isCompleted',
          true,
        ),
      ],
    );

    blocTest<TodoCubit, TodoState>(
      'emits [TodoLoading, TodoLoaded] with empty list when deleteTodo is called',
      build: () => todoCubit,
      act: (cubit) {
        // First add a todo, then delete it
        cubit.addTodo(title: 'Test Todo', description: 'Test Description');
        cubit.deleteTodo(cubit.todos.first.id);
      },
      expect: () => [
        // First addTodo emits
        const TodoLoading(),
        isA<TodoLoaded>().having(
          (state) => state.todos.length,
          'todos length',
          1,
        ),
        // Then deleteTodo emits
        const TodoLoaded(todos: []),
      ],
    );

    test('getters return correct values', () {
      // Add some todos
      todoCubit.addTodo(title: 'Todo 1', description: 'Description 1');
      todoCubit.addTodo(title: 'Todo 2', description: 'Description 2');
      todoCubit.toggleTodo(todoCubit.todos.first.id);

      expect(todoCubit.todos.length, equals(2));
      expect(todoCubit.completedTodosCount, equals(1));
      expect(todoCubit.pendingTodosCount, equals(1));
    });
  });
}
