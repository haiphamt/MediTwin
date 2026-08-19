# Layout & Responsive Design Rules

This document defines the non-negotiable layout and responsiveness standards for the MediTwin project.

## 1. Zero Overflow Policy
* **Horizontal/Vertical Overflows**: No screen, widget, dialog, bottom sheet, or list item may produce `RenderFlex` overflow (horizontal or vertical), bottom/right/left overflows, viewport bounds errors, or `BoxConstraints` exceptions.
* **Console Warnings**: Running the project in Debug mode must produce zero layout warnings or layout-related exceptions in the console.

## 2. Horizontal Wrapping (Rows)
* Every dynamic, user-generated, or localizable text widget inside a `Row` must be wrapped in `Expanded` or `Flexible`.
* Long texts must handle overflow using `maxLines` and `overflow: TextOverflow.ellipsis` where appropriate.
* Never allow text widgets to push interactive elements or other widgets out of the viewport.

## 3. Scrollable Modal Containers
* Every dialog, bottom sheet, and modal overlay containing form inputs (`TextField`) or dynamic lists must wrap its contents inside a scrollable widget (e.g., `SingleChildScrollView` or `ListView`) to handle keyboard visibility and different screen heights without layout exceptions.

## 4. Constraint-based Sizing
* Do not use hardcoded width or height values for widgets hosting content of variable length.
* Prefer layout adapters such as `Expanded`, `Flexible`, `BoxConstraints`, `AspectRatio`, `LayoutBuilder`, or `MediaQuery` to allow smooth responsive resizing down to a minimum width of **320dp** and up to tablet sizes.

## 5. Safe Area and Insets
* Keep all interactive elements (buttons, inputs) and titles inside the visible viewport by respecting `SafeArea` (notch, status bar, gesture indicators) and keyboard insets.
