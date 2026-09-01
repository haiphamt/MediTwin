# Coding Standards & Conventions - MediTwin

> [!NOTE]
> This document defines the coding standards, folder conventions, state management rules, and class naming suffixes for the MediTwin codebase. All contributors must follow these rules.

---

## 1. Feature-First Folder Structure

Code must be organized by features (e.g. `auth`, `medicine`, `family`, `community`, `health_profile`, `ai_assistant`) under `lib/features/`.
Inside each feature, implement Clean Architecture layers:

1.  **Domain Layer**:
    *   `models/`: Plain Dart entities representing the core data structures (e.g., `medicine_model.dart`).
    *   `repositories/`: Abstract repository interfaces defining business operations (e.g., `medicine_repository.dart`). No Flutter dependency.
2.  **Data Layer**:
    *   `datasources/`: Local SQLite handlers or Remote API request executors.
    *   `dtos/`: Data Transfer Objects for JSON parsing.
    *   `repositories/`: Core implementations of domain repository interfaces (e.g., `medicine_repository_impl.dart`).
3.  **Presentation Layer**:
    *   `providers/`: Riverpod providers managing states.
    *   `screens/`: Main full-screen widgets.
    *   `widgets/`: Smaller, reusable layout widgets.

---

## 2. State Management Rules (Riverpod)

*   **Async Value Wrappers**: All asynchronous operations must be wrapped inside `AsyncValue` to handle states: loading, data, and error.
*   **Separation of Logic**: Widgets must not contain business logic or data processing. Widgets should only:
    *   Listen to providers using `ref.watch(provider)`.
    *   Trigger actions using `ref.read(provider.notifier).action()`.
*   **Widget Types**: Prefer `ConsumerWidget` or `ConsumerStatefulWidget` over standard widgets. Only use standard `StatefulWidget` for localized UI controllers (e.g. `TextEditingController`, `AnimationController`).

---

## 3. Naming Conventions

*   **Files**: `snake_case` (e.g., `medicine_detail_screen.dart`).
*   **Classes / Enums / Widgets**: `PascalCase` (e.g., `MedicineDetailScreen`).
*   **Variables / Functions**: `camelCase` (e.g., `fetchMedicineList()`, `isLoading`).
*   **Constants**: `camelCase` marked as `static const` (e.g., `static const double defaultPadding = 16.0;`).
*   **Mandatory Suffixes**:
    *   Màn hình chính: `...Screen` (e.g., `HomeScreen`).
    *   Reusable UI Card: `...Card` or `...Widget` (e.g., `DoctorCard`).
    *   State Manager Class: `...Provider` or `...Notifier`.
    *   Repository Interface: `...Repository`.
    *   Repository Implementation: `...RepositoryImpl`.
    *   Data Model: `...Model`.
    *   Bottom Sheet Layout: `...BottomSheet`.
    *   Dialog Overlay: `...Dialog`.

---

## 4. General Formatting & Linter

*   Enable standard `flutter_lints` rules defined in `analysis_options.yaml`.
*   Run the Dart static analyzer before committing:
    ```bash
    flutter analyze
    ```
    Commits are blocked if any static analysis warnings are found.
*   Ensure that all user-facing strings are localized via `AppLocalizations` rather than hardcoded in the presentation layer.
