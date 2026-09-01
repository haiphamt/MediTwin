# Design System & UI Components - MediTwin

> [!NOTE]
> This document details the visual style guide, styling tokens, and core layout constants used to build interfaces in MediTwin.

---

## 1. Color Palette

The color system is divided into two distinct configurations (Mobile Healthcare and Admin Web Dashboard), both utilizing a clean, therapeutic blue and slate palette.

### 1.1. Mobile Application Palette (Patient & Doctor)
*Source: `ui_ux_specification.md`*

| Token | Color | Hex Code | Usage |
| :--- | :--- | :--- | :--- |
| **Primary** | Modern Blue | `#5B8DEF` | Brand colors, primary buttons, FABs, active tabs. |
| **Secondary** | Pastel Blue | `#99C2FF` | Selection indicators, highlights. |
| **Accent** | Light Blue | `#E6F0FF` | Selected chip backdrop, active state container. |
| **Background** | Slate 50 | `#F8FAFC` | Mobile canvas background (cool-tinted off-white). |
| **Surface** | Pure White | `#FFFFFF` | Card backdrops, bottom sheets, dialog layouts. |
| **Text Primary** | Slate 800 | `#1E293B` | Screen titles, section headings, main body copy. |
| **Text Secondary**| Slate 500 | `#64748B` | Subheadings, dates, inactive text labels. |
| **Success** | Soft Green | `#81C784` | Intake confirmations, success status indicator. |
| **Warning** | Soft Orange | `#FFB74D` | Unsynced queue queue, missing permissions. |
| **Danger/Error** | Soft Red | `#EF8B8B` | Deletion buttons, allergies warning tags. |
| **Offline** | Slate 400 | `#94A3B8` | Offline connection banner backdrop. |
| **Border** | Slate 200 | `#E2E8F0` | Thin borders around cards and partitions. |

---

### 1.2. Admin Web Dashboard Palette
*Source: `DESIGN.md`*

Admins utilize a slightly deeper medical corporate blue scale to convey managerial authority.
*   **Primary Admin Blue**: `#00418f` (or `#0058bc` for active items)
*   **Secondary Admin Blue**: `#0070eb`
*   **Tertiary Cyan**: `#00c4df` (used for highlight tags)
*   **Surface Containers**: Scale from `#eff4ff` (lowest) to `#d3e4fe` (highest) to create visual grouping.

---

## 2. Typography

The system uses **Manrope** (Admin/Doctor) and **Inter / Roboto** (Patient Mobile) to deliver high legibility.

*   **Display Large (Screen Title)**: 24sp / 32sp, Bold, Slate 800 (Line Height: 32dp)
*   **Headline Medium (Section Header)**: 20sp / 22sp, Semi-bold, Slate 800 (Line Height: 28dp)
*   **Headline Small (Card Title)**: 18sp, Bold, Slate 800 (Line Height: 24dp)
*   **Body Large (Main Body)**: 16sp, Regular, Slate 800 (Line Height: 24dp)
*   **Body Medium (Secondary Sub-text)**: 14sp / 15sp, Medium, Slate 500 (Line Height: 20dp)
*   **Label Small (Hints/Dates)**: 10sp / 13sp, Medium, Slate 500 (Line Height: 14dp)
*   **Label Large (Button Text)**: 16sp, Semi-bold, White or Slate 800

---

## 3. Spacing, Metrics & Radii

To establish consistency, all layout structures must match the following parameters:

*   **System Margin**: `24dp` (Mobile padding), `16dp` (Admin desktop gutter).
*   **Card Padding**: `16dp` or `20dp`.
*   **Section Spacing**: `32dp`.
*   **Touch Target Minimum**: `48dp` (Accessibility standard for interactive items).
*   **Corner Radii**:
    *   **Cards & Dialogs**: `28dp` (Mobile), `24dp` (Admin cards).
    *   **Buttons**: `100dp` (Stadium border) or `12dp` (Admin inputs/buttons).
    *   **Chips**: `24dp` or `8dp` (Admin Category chips).
    *   **Bottom Sheet Top Borders**: `36dp` (top-left/right).

---

## 4. Depth & Elevation Rules

1.  **Gradients Constraint**: Gradients are **strictly forbidden** for Buttons and Cards. Only very subtle gradients may be used in Hero Headers or Dashboard banners.
2.  **Elevation Profile**:
    *   **Flat Mode (Default Cards)**: Border `1dp` of color `#E2E8F0` on `#FFFFFF` background.
    *   **Elevated Mode (Floating Sheets, Menus, Active Cards)**: Diffused shadow tinted at 4% with the primary blue brand color to avoid harsh grays.
        *   *Shadow CSS/Canvas configuration*: `rgba(0, 88, 188, 0.04)` with a `10px` blur.
