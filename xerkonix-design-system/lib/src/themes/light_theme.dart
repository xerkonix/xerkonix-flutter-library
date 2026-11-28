import 'package:flutter/material.dart';

import '../palette/color.dart';
import '../ds/ds_fonts.dart';
import '../ds/ds_theme.dart';
import 'xerkonix_theme.dart';

/// Public light [ThemeData]. Delegates to [XkDsTheme] so existing
/// `XkLightTheme.themeData` callers (example included) get current roles —
/// ice primary, panel cards, ds inputs — not aqua gem / glass cards.
///
/// Brand state / temperature (`bad`, `cool`) stay as allowed differences.
class XkLightTheme extends XkTheme {
  XkLightTheme._();

  static ThemeData get themeData => XkDsTheme.themeData(
        Brightness.light,
        fontFamily: XkDsFonts.family,
        error: XkColor.bad,
        onError: XkColor.inkInverse,
        tertiary: XkColor.cool,
        onTertiary: XkColor.groundHi,
      );
}
