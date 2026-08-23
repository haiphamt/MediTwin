/// Hệ thống Spacing nhất quán — bội số 4px
/// Dùng AppSpacing.xxx thay vì hardcode số bất kỳ
class AppSpacing {
  // ── Base Grid: 4px ────────────────────────────────────────────────────
  static const double xs  = 4.0;   // 4px  — icon gap, tiny margin
  static const double sm  = 8.0;   // 8px  — inline elements
  static const double md  = 12.0;  // 12px — compact padding
  static const double lg  = 16.0;  // 16px — standard padding
  static const double xl  = 20.0;  // 20px — card inner gap
  static const double xxl = 24.0;  // 24px — section gap
  static const double x3l = 32.0;  // 32px — major section gap
  static const double x4l = 40.0;  // 40px — page-level gap
  static const double x5l = 48.0;  // 48px — hero section

  // ── Border Radius ─────────────────────────────────────────────────────
  static const double radiusXS  = 6.0;   // Tiny chips, small badges
  static const double radiusSM  = 8.0;   // Buttons, inputs
  static const double radiusMD  = 12.0;  // Cards inner sections
  static const double radiusLG  = 16.0;  // Cards, panels
  static const double radiusXL  = 20.0;  // Dialog, modal
  static const double radiusXXL = 24.0;  // Hero banner, sidebar
  static const double radiusFull = 100.0; // Pill buttons, badges

  // ── Sidebar ───────────────────────────────────────────────────────────
  static const double sidebarWidth         = 64.0;  // Collapsed
  static const double sidebarWidthExpanded = 232.0; // Expanded
  static const double topBarHeight         = 72.0;
}
