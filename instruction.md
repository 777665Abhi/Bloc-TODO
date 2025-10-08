# Todo App with BLoC State Management

A Flutter application that demonstrates BLoC (Business Logic Component) state management pattern for managing todo tasks.

## Features

- **Splash Screen**: Animated splash screen with app branding
- **Todo List**: Display all todos with completion status
- **Add New Todo**: Create new todo tasks with title and description
- **Toggle Completion**: Mark todos as completed/incomplete
- **Delete Todo**: Remove todos with confirmation dialog
- **Real-time Updates**: UI updates automatically when state changes
- **Error Handling**: Proper error states and user feedback
- **Empty State**: User-friendly message when no todos exist

## Architecture

The app follows clean architecture principles with BLoC pattern:

### Project Structure
```
lib/
├── bloc/
│   ├── todo_bloc.dart      # Main BLoC class
│   ├── todo_event.dart     # Events for BLoC
│   └── todo_state.dart     # States for BLoC
├── models/
│   └── todo.dart           # Todo entity/model
├── screens/
│   ├── splash_screen.dart  # App splash screen
│   ├── todo_list_screen.dart # Main todo list
│   └── add_todo_screen.dart  # Add new todo form
└── main.dart               # App entry point
```

### BLoC Pattern Implementation

#### Events (`todo_event.dart`)
- `LoadTodos`: Load all todos
- `AddTodo`: Add a new todo
- `UpdateTodo`: Update existing todo
- `DeleteTodo`: Delete a todo
- `ToggleTodo`: Toggle completion status

#### States (`todo_state.dart`)
- `TodoInitial`: Initial state
- `TodoLoading`: Loading state
- `TodoLoaded`: Success state with todos list
- `TodoError`: Error state with message

#### BLoC (`todo_bloc.dart`)
- Handles all business logic
- Manages in-memory todo storage
- Emits appropriate states based on events

## Dependencies

The app uses the following key dependencies:

```yaml
dependencies:
  flutter_bloc: ^8.1.3    # BLoC state management
  bloc: ^8.1.2            # Core BLoC library
  equatable: ^2.0.5       # Value equality
  uuid: ^4.2.1            # Unique ID generation
```

## Getting Started

### Prerequisites
- Flutter SDK (>=3.4.3)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone or download the project**
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the app**:
   ```bash
   flutter run
   ```

### Running on Different Platforms

- **Android**: `flutter run` (with Android device/emulator connected)
- **iOS**: `flutter run` (with iOS simulator/device connected)
- **Web**: `flutter run -d chrome`
- **Desktop**: `flutter run -d windows` (or macos/linux)

## Usage Guide

### 1. App Launch
- The app starts with an animated splash screen
- After 3 seconds, it navigates to the main todo list

### 2. Viewing Todos
- The main screen shows all your todos
- Each todo displays:
  - Title and description
  - Creation date and time
  - Completion status (checkbox)
  - Completion date (if completed)

### 3. Adding New Todos
- Tap the "+" floating action button
- Fill in the title (required) and description (optional)
- Tap "Add Todo" to save
- The app validates input and shows success message

### 4. Managing Todos
- **Mark Complete**: Tap the checkbox to toggle completion
- **Delete**: Tap the delete icon and confirm in the dialog
- **View Details**: All information is visible in the list

### 5. Empty State
- When no todos exist, a friendly message guides you to add your first todo

## Key Features Explained

### State Management
- Uses BLoC pattern for predictable state management
- All UI updates are reactive to state changes
- Business logic is separated from UI components

### Data Model
- `Todo` class with immutable properties
- Uses `Equatable` for value equality
- Includes creation and completion timestamps

### User Experience
- Loading states during operations
- Error handling with retry options
- Confirmation dialogs for destructive actions
- Success feedback with snackbars
- Form validation for data integrity

### UI/UX Design
- Material Design 3 components
- Consistent theming throughout the app
- Responsive layout for different screen sizes
- Smooth animations and transitions

## Code Quality

The app follows Flutter and Dart best practices:

- **Type Safety**: All variables and functions are properly typed
- **Immutability**: Data models are immutable using `copyWith`
- **Separation of Concerns**: Clear separation between UI, business logic, and data
- **Error Handling**: Comprehensive error handling and user feedback
- **Code Organization**: Well-structured file organization
- **Documentation**: Clear comments and documentation

## Customization

### Adding New Features
1. **New Events**: Add to `todo_event.dart`
2. **New States**: Add to `todo_state.dart`
3. **Business Logic**: Implement in `todo_bloc.dart`
4. **UI Components**: Create new screens/widgets

### Theming
- Modify `ThemeData` in `main.dart`
- Customize colors, fonts, and component styles
- Support for light/dark themes

### Data Persistence
Currently uses in-memory storage. To add persistence:
1. Create a repository interface
2. Implement local storage (SQLite, Hive, etc.)
3. Update BLoC to use repository
4. Add data migration logic

## Testing

The app structure supports easy testing:

- **Unit Tests**: Test BLoC logic independently
- **Widget Tests**: Test UI components
- **Integration Tests**: Test complete user flows

## Performance Considerations

- **Efficient Rebuilds**: BLoC ensures only necessary widgets rebuild
- **Memory Management**: Proper disposal of controllers and streams
- **List Performance**: Uses `ListView.builder` for large lists
- **State Optimization**: Minimal state updates to prevent unnecessary rebuilds

## Troubleshooting

### Common Issues

1. **Dependencies not found**:
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Build errors**:
   - Check Flutter version compatibility
   - Ensure all imports are correct
   - Verify pubspec.yaml syntax

3. **State not updating**:
   - Check BLoC event emission
   - Verify BlocBuilder/BlocListener usage
   - Ensure proper context passing

### Debug Mode
- Use `flutter run --debug` for detailed logs
- Check Flutter Inspector for widget tree
- Use BLoC Inspector for state debugging

## Future Enhancements

Potential improvements for the app:

- **Data Persistence**: SQLite or cloud storage
- **Categories**: Organize todos by categories
- **Due Dates**: Add deadline functionality
- **Search/Filter**: Find todos quickly
- **Notifications**: Remind users of pending tasks
- **Dark Theme**: Support for dark mode
- **Offline Support**: Work without internet
- **Data Export**: Export todos to various formats

## Contributing

When contributing to this project:

1. Follow the existing code style
2. Add tests for new features
3. Update documentation
4. Ensure all features work on target platforms
5. Follow Flutter best practices

## License

This project is for educational purposes and demonstrates BLoC state management in Flutter.

