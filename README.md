## Project Overview

This application is a cross-platform Todo App built with Flutter, designed for productivity, modern aesthetics, and user-friendly interactions. It emphasizes clear task management, insightful statistics, offline-first experience, and consistent interface across light and dark themes.

***

## Table of Contents

- [Project Overview](#project-overview)
- [App Architecture](#app-architecture)
- [UI/UX Design Principles](#uiux-design-principles)
- [State Management](#state-management)
- [Dark Mode](#dark-mode)
- [Main Screens \& Components](#main-screens--components)
- [Data Model](#data-model)
- [Persistence Layer](#persistence-layer)
- [Extensibility](#extensibility)
- [Known Issues \& Considerations](#known-issues--considerations)

***

## App Architecture

- **Layered Structure:** Modular separation of concerns (UI, State, Models, Storage, Utilities).
- **Provider Pattern:** Utilizes the `provider` package for scalable state management.
- **Reactive Updates:** UI observes app state and rebuilds selectively for performance and responsiveness.
- **Theme-Awareness:** Color and text style choices consistently react to theme changes.

***

## UI/UX Design Principles

- **Clarity \& Focus:** Minimalist layouts; only essential information is surfaced.
- **Modern Components:** Rounded cards, subtle drop-shadows, iconography, and micro-animations.
- **Accessibility:** Sufficient color contrast (WCAG AA), scalable fonts, large tap targets, and visual feedback.
- **Platform Adaptivity:** Looks crisp on iOS/Android; supports various device sizes.
- **User-Centric Flows:**
    - First launch shows an empty state that encourages task creation with concise calls-to-action.
    - All interactive controls afford direct manipulation (taps, swipes, toggles).

***

## State Management

- **Provider (`TodoProvider`):** Central state for all todos, filters, search, and dark mode tracking.
- **ChangeNotifier:** Triggers UI rebuilds only when necessary.
- **Persistence Gateways:** State is synced with disk after every CRUD event.

***

## Dark Mode

- **Theme Mode Integration:** Uses Flutter’s `ThemeMode.light` and `ThemeMode.dark` with a custom toggle.
- **Theme-Persistent:** User preference is remembered between app launches (via `shared_preferences`).
- **Theme-aware Widgets:** All backgrounds, text, input fields, and custom components adapt based on `Theme.of(context)`.

***

## Main Screens \& Components

### 1. **Home/Tasks List**

- **Search Bar** at top.
- **Filter Chips** for task status and priority, responsive to theme.
- **Statistics Banner** (shows completion rate, active count, etc.).
- **Task Cards**: Show title, description, priority badge (color-coded), due date, and quick actions (edit, complete, delete).
- **Floating Action Button** to add new tasks.


### 2. **Add/Edit Task Dialog/Screen**

- **Form Inputs:** Title, (optional) Description, (optional) Category, Priority Picker (chips/dropdown), Due Date (with picker), Time Picker (supporting both keyboard and dial modes).
- **Theme-adaptive Inputs:** All fields and pickers style for both light and dark mode.
- **Preview Card:** Live preview of task styling as the user types.


### 3. **Statistics**

- **Overview Cards:** Total tasks, completed, time spent, completion rate.
- **Priority Distribution:** Progress bars and counts for each priority level.
- **Recent Completions:** List of latest tasks marked as complete.


### 4. **Settings**

- **Appearance:** Dark mode toggle.
- **Notifications:** Placeholder for reminders/sounds.
- **Data \& Storage:** Local storage status, clear all data option.
- **About:** Version, attributions, app info.

***

## Data Model

**TodoModel:**

```dart
class TodoModel {
  String id;
  String title;
  String? description;
  bool isCompleted;
  DateTime createdAt;
  DateTime updatedAt;
  TodoPriority priority;
  String? category;
  DateTime? dueDate;
  String? dueTime;
  bool isAllDay;
  int timeSpent;
}
```

- **Priority:** Enum with color mapping and display names.
- **Extensions:** Used for color and display mapping for priorities.

***

## Persistence Layer

- **Local-Only**: Uses a custom `StorageService` (typically JSON serialization to local files or key-value store via `shared_preferences`).
- **No Cloud Dependency:** All data remains on-device unless extended.
- **Load-on-Init:** Todos and theme settings are loaded at app startup.
- **No Default Tasks:** Fresh installs show “No tasks yet” until user creates their own.

***

## Extensibility

- **Easily Add Features:** (Notifications, Categories, Cloud Sync)
- **Platform Hooks:** All code is Flutter best-practice for multi-platform builds.
- **Theming:** Swappable themes can be further extended (e.g., custom color pickers).

***

## Known Issues \& Considerations

- **Material 3 TimePicker:** On some Flutter versions, using keyboard-mode time picker can throw constraint exceptions; custom time picker dialog is provided as a fallback.
- **No Multi-user/Cloud:** Local storage only; extensions needed for account sync.
- **No Push Notifications:** The notification feature is scaffolded but not active by default.

***

## Visual/Brand References

- **Figma-inspired UI:** Rounded components, shadows, gradient effects at the top, clean icons.
- **Color Palette:** Primary color for highlights, semantic colors for priorities, dark grays for backgrounds in dark mode.
- **Light/Dark Comparisons:** All UI elements retain legibility and contrast in both themes.

***

## Change Log \& Contribution

For issues, pull requests, or feature ideas, see [CONTRIBUTING.md] and [CHANGELOG.md] (if available).

***

This template can be adapted for any modern, production-strength Flutter project and demonstrates your attention to both engineering and user experience design! Add screenshots/GIFs if you want to further enhance your GitHub documentation.

