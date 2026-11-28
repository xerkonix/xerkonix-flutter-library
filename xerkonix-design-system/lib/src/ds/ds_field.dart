import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ds_surface.dart';
import 'ds_tokens.dart';
import 'ds_type.dart';

/// DS `.field` / `.input` — external label, 46h, 10r, input fill/border.
///
/// Material `InputDecorationTheme` (aqua / floating label / filled glass)
/// must not paint on [child]. Use [inputThemeOf] / [inputDecoration].
class XkDsField extends StatelessWidget {
  const XkDsField({
    super.key,
    required this.child,
    this.label,
    this.enabled = true,
    this.error = false,
    this.borderRadius,
  });

  final Widget child;
  final String? label;
  final bool enabled;
  final bool error;

  /// Override for the input chrome. Null uses [XkDsTokens.fieldRadius].
  final BorderRadius? borderRadius;

  /// Tab 은 글자 삽입이 아니라 다음/이전 Flutter focus 로 간다.
  ///
  /// 웹 `TextField` 가 브라우저 input 순환에만 남으면 회사 워드마크에
  /// 순방향 Tab 이 닿지 않는다. `requestFocus` 주입이 아니다.
  static KeyEventResult tabMovesToNeighbor(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey != LogicalKeyboardKey.tab) {
      return KeyEventResult.ignored;
    }
    final Set<LogicalKeyboardKey> down =
        HardwareKeyboard.instance.logicalKeysPressed;
    final bool back =
        down.contains(LogicalKeyboardKey.shiftLeft) ||
        down.contains(LogicalKeyboardKey.shiftRight);
    if (back) {
      node.previousFocus();
    } else {
      node.nextFocus();
    }
    return KeyEventResult.handled;
  }

  static InputDecorationTheme inputThemeOf(Brightness brightness) {
    final XkDsTokens t = XkDsTokens.of(brightness);
    return InputDecorationTheme(
      filled: false,
      fillColor: XkDsTokens.clear,
      isDense: true,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      hintStyle: XkDsType.field(color: t.muted),
      labelStyle: XkDsType.field(color: t.muted),
      helperStyle: XkDsType.label(color: t.muted),
      errorStyle: XkDsType.label(color: t.accentDeep),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
    );
  }

  static InputDecoration inputDecoration({
    String? hintText,
    String? helperText,
    String? errorText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: false,
      isDense: true,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final XkDsTokens t = XkDsTokens.of(brightness);
    final Widget stripped = Theme(
      data: Theme.of(
        context,
      ).copyWith(inputDecorationTheme: inputThemeOf(brightness)),
      child: child,
    );
    final Widget input = _DsInputChrome(
      tokens: t,
      enabled: enabled,
      error: error,
      borderRadius: borderRadius,
      child: stripped,
    );
    final String? name = label?.trim();
    if (name == null || name.isEmpty) {
      return input;
    }
    // Measured 2026-09-20 (field-semantics-dump.json): MergeSemantics +
    // visible Text + Semantics(label, container:true) made
    // getSemantics(TextField) a 74px parent with the name but
    // isTextField=false / isObscured=false. The editable child kept the
    // flags and a second copy of the name (labelHits=2).
    // Visual Text is excluded; the name is attached on the input so the
    // text-field node itself has the exact label and flags.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ExcludeSemantics(
          child: Text(name, style: XkDsType.label(color: t.ink)),
        ),
        const SizedBox(height: 8),
        Semantics(label: name, child: input),
      ],
    );
  }
}

class _DsInputChrome extends StatefulWidget {
  const _DsInputChrome({
    required this.tokens,
    required this.child,
    required this.enabled,
    required this.error,
    this.borderRadius,
  });

  final XkDsTokens tokens;
  final Widget child;
  final bool enabled;
  final bool error;
  final BorderRadius? borderRadius;

  @override
  State<_DsInputChrome> createState() => _DsInputChromeState();
}

class _DsInputChromeState extends State<_DsInputChrome> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final XkDsTokens t = widget.tokens;
    final bool focused = _focused && widget.enabled;
    // DS #119: rest edge `--input-border` (3:1 on the ground). Error is an
    // ink edge plus an inner 1px line (`inset 0 0 0 1px var(--accent-deep)`),
    // not colour alone. Focus is an ink edge plus a separate 2px
    // `--focus-ring` outline 2px outside it; with an error both stay.
    final bool error = widget.error && widget.enabled;
    final Color border = error
        ? t.accentDeep
        : focused
        ? t.focusRing
        : t.inputBorder;
    final BorderRadius radius =
        widget.borderRadius ??
        BorderRadius.circular(XkDsTokens.fieldRadius);
    final Widget chrome = DecoratedBox(
      key: const ValueKey<String>('xk-ds-field-chrome'),
      decoration: BoxDecoration(
        color: t.inputFill,
        borderRadius: radius,
        border: XkDsEdge(color: border, ring: error ? t.accentDeep : null),
      ),
      child: DefaultTextStyle.merge(
        style: XkDsType.field(color: t.ink),
        child: widget.child,
      ),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (bool next) {
        if (next != _focused) {
          setState(() => _focused = next);
        }
      },
      child: Opacity(
        opacity: widget.enabled ? 1 : XkDsTokens.disabledOpacity,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: XkDsTokens.controlHeight,
          ),
          child: XkDsFocusRing(
            show: focused,
            color: t.focusRing,
            borderRadius: radius,
            offset: XkDsTokens.inputFocusRingOffset,
            ringKey: const ValueKey<String>('xk-ds-field-focus-ring'),
            child: chrome,
          ),
        ),
      ),
    );
  }
}
