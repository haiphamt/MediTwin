# Git Workflow & Pull Request Process - MediTwin

> [!NOTE]
> This document outlines the Git branching strategy, commit guidelines, code review flow, and Definition of Done (DoD) to align our engineering processes.

---

## 1. Branching Strategy

The repository follows a modified Git Flow model:

*   `main`: Staging and stable releases. Code here is tested and ready to deploy.
*   `develop`: Integration branch for features. Daily development is merged here.
*   `feature/<name>`: Short-lived branches created for specific tasks (e.g. `feature/ocr-prescription`). Created off `develop` and merged back via Pull Request.
*   `hotfix/<name>`: Created off `main` to address production bugs, merged into both `main` and `develop`.

---

## 2. Commit Message Guidelines

Commits should be semantic, using the following prefixes:
*   `feat`: A new user-facing capability (e.g. `feat: add direct inventory stepper`).
*   `fix`: A bug fix (e.g. `fix: resolve keyboard occlusion on add-medicine sheet`).
*   `docs`: Documentation changes only (e.g. `docs: restructure system database design`).
*   `style`: Code style formatting (e.g. `style: run flutter format`).
*   `refactor`: Code changes that neither fix a bug nor add a feature (e.g. `refactor: extract app header widget`).
*   `test`: Adding or correcting tests (e.g. `test: add responsive test breakpoints`).

---

## 3. Pull Request & Code Review Workflow

*   **Responsible Role**: Developers, Tech Lead.
*   **Entry Criteria**:
    *   A feature branch `feature/<name>` is complete.
    *   Code compiles locally with zero analysis warnings (`flutter analyze` passes).
    *   Pre-commit encoding check passes (`dart run scripts/check_encoding.dart` succeeds).
*   **Exit Criteria**:
    *   Branch has been merged into `develop`.
    *   Feature branch is deleted.
*   **Quality Gate**:
    *   At least one peer review approval.
    *   Automatic CI pipeline builds and tests pass.
*   **Failure Handling**:
    *   If static analysis or tests fail in CI, the PR merge is blocked. The developer must commit fixes to the feature branch to trigger rebuilding.

---

## 4. Definition of Done (DoD)

A task is considered complete and ready to merge only when:
*   [ ] The code complies with Clean Architecture folder structures and Riverpod rules.
*   [ ] UI components match the Design System tokens (sizes, colors, stadium border, shadow tinting).
*   [ ] The layout is responsive, supporting a minimum width of **320dp** without vertical/horizontal overflows.
*   [ ] All user-facing strings are localized under the `app_vi.arb` file (and optionally `app_en.arb`).
*   [ ] The static analyzer (`flutter analyze`) returns no warnings.
*   [ ] Code is formatted (`flutter format .`).
*   [ ] Pre-commit encoding validation runs successfully (`dart run scripts/check_encoding.dart` passes).
