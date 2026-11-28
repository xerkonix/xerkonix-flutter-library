import 'package:flutter/material.dart';

import '../palette/color.dart';
import '../ds/ds_fonts.dart';
import '../ds/ds_theme.dart';
import 'xerkonix_theme.dart';

/// Public dark [ThemeData]. Delegates to [XkDsTheme] so existing
/// `XkDarkTheme.themeData` callers get current roles (canvas #111111, ice
/// primary, panel / overlay chrome) — not product #141414 or aqua gem.
class XkDarkTheme extends XkTheme {
  XkDarkTheme._();

  static ThemeData get themeData => XkDsTheme.themeData(
        Brightness.dark,
        fontFamily: XkDsFonts.family,
        error: XkColor.darkBad,
        onError: XkColor.darkInk,
        tertiary: XkColor.darkCool,
        onTertiary: XkColor.darkGroundHi,
      );
}
