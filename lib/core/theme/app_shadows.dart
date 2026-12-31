import 'package:material_ui/material_ui.dart';

/// Shadows for surfaces that float above the page. Cards have a border instead.
/// A proposal: the Figma file was not checked for shadow styles.
abstract final class AppShadows {
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x14111815), blurRadius: 12, offset: Offset(0, 4)),
  ];

  /// The floating tab bar.
  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x24111815), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// The highlight of the open tab, and while a finger holds it.
  static const List<BoxShadow> lens = [
    BoxShadow(color: Color(0x14111815), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> lensHeld = [
    BoxShadow(color: Color(0x29111815), blurRadius: 14, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> sheet = [
    BoxShadow(color: Color(0x1F111815), blurRadius: 24, offset: Offset(0, -4)),
  ];
}
