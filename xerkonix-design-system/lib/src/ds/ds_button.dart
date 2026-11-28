import 'package:flutter/material.dart';

import 'ds_app_surface.dart';
import 'ds_surface.dart';
import 'ds_tokens.dart';
import 'ds_type.dart';

/// DS `.btn-secondary` / `.btn-quiet` / `.btn-text`.
///
/// Interaction matches `.btn`: hover `translateY(-2px)` except `.btn-text`,
/// `:active` `translateY(0)`, focus outline 3/4 (no layout growth),
/// disabled 40%. Values from `ds/tokens.css` — not aqua glass-ctl.
///
/// Inside an emphasis-dark band ([XkDsEmphasisDark]) the faces read the
/// dark token block through the theme brightness; there is no other inverted
/// context (the ink first-impression plane was retired).
enum XkDsButtonKind { secondary, quiet, text }

class XkDsButton extends StatefulWidget {
  const XkDsButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.kind = XkDsButtonKind.secondary,
    this.expanded = false,
    this.semanticFill,
    this.semanticRole,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final XkDsButtonKind kind;
  final bool expanded;

  /// Allowed brand state / danger fill (`ok` / `warn` / `bad` / info ink).
  /// When set, chrome (height, radius, hover lift, focus) stays ds
  /// but the face is not secondary.
  final Color? semanticFill;

  /// `success` / `warning` / `error` / `info` — explicit state marker.
  final String? semanticRole;

  @override
  State<XkDsButton> createState() => _XkDsButtonState();
}

class _XkDsButtonState extends State<XkDsButton> {
  bool _hover = false;
  bool _focus = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final XkDsTokens t = XkDsTokens.of(Theme.of(context).brightness);
    final bool enabled = widget.onPressed != null;
    final bool hover = _hover && enabled;
    final bool pressed = _pressed && enabled;
    final bool lift =
        widget.kind != XkDsButtonKind.text && hover && !pressed;
    final Color fill;
    final Color border;
    final List<BoxShadow> shadows;
    final Color label;
    final Color? semantic = widget.semanticFill;
    if (semantic != null) {
      fill = hover ? Color.lerp(semantic, t.controlMark, 0.10)! : semantic;
      border = semantic;
      shadows = enabled ? t.secondaryShadow : const <BoxShadow>[];
      label = semantic.computeLuminance() > 0.45 ? t.ink : t.surfaceRaised;
    } else {
      switch (widget.kind) {
        case XkDsButtonKind.secondary:
          fill = hover ? t.secondaryHover : t.secondaryFill;
          border = t.secondaryBorder;
          shadows = enabled ? t.secondaryShadow : const <BoxShadow>[];
          label = t.ink;
        case XkDsButtonKind.quiet:
          // `.btn-quiet` is the old name of `.btn-secondary`: same 3:1 edge.
          fill = hover ? t.controlHover : XkDsTokens.clear;
          border = t.secondaryBorder;
          label = t.ink;
          shadows = const <BoxShadow>[];
        case XkDsButtonKind.text:
          fill = XkDsTokens.clear;
          border = XkDsTokens.clear;
          shadows = const <BoxShadow>[];
          label = t.ink;
      }
    }

    Widget face = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: XkDsTokens.controlHeight,
      ),
      child: DecoratedBox(
        key: ValueKey<String>(
          widget.semanticRole != null
              ? 'xk-ds-semantic-${widget.semanticRole}-fill'
              : 'xk-ds-${widget.kind.name}-fill',
        ),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(
            widget.kind == XkDsButtonKind.text
                ? 5
                : XkDsTokens.controlRadius,
          ),
          border: XkDsEdge(color: border),
          boxShadow: shadows,
        ),
        child: Padding(
          padding: widget.kind == XkDsButtonKind.text
              ? const EdgeInsets.symmetric(horizontal: 2, vertical: 11)
              : const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: DefaultTextStyle.merge(
            style: XkDsType.button(color: label),
            child: IconTheme(
              data: IconThemeData(color: label, size: 16),
              child: Center(
                widthFactor: widget.expanded ? null : 1,
                heightFactor: 1,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.expanded) {
      face = SizedBox(width: double.infinity, child: face);
    }

    if (_focus && enabled) {
      const double outset =
          XkDsTokens.focusOutlineOffset +
          XkDsTokens.focusOutlineWidth;
      face = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          face,
          Positioned(
            left: -outset,
            top: -outset,
            right: -outset,
            bottom: -outset,
            child: IgnorePointer(
              child: DecoratedBox(
                key: const ValueKey<String>('xk-ds-button-focus-ring'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    XkDsTokens.controlRadius + outset,
                  ),
                  border: Border.all(
                    color: t.focusRing,
                    width: XkDsTokens.focusOutlineWidth,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    Widget button = Semantics(
      button: true,
      enabled: enabled,
      identifier: widget.semanticRole == null
          ? null
          : 'xk-button-${widget.semanticRole}',
      child: MouseRegion(
        onEnter: enabled ? (_) => setState(() => _hover = true) : null,
        onExit: enabled
            ? (_) => setState(() {
                _hover = false;
                _pressed = false;
              })
            : null,
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: FocusableActionDetector(
          enabled: enabled,
          onFocusChange: (bool has) => setState(() => _focus = has),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (ActivateIntent intent) {
                widget.onPressed?.call();
                return null;
              },
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (ButtonActivateIntent intent) {
                widget.onPressed?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: enabled
                ? () => setState(() => _pressed = false)
                : null,
            onTap: widget.onPressed,
            child: AnimatedSlide(
              duration: XkDsTokens.motion,
              curve: XkDsTokens.ease,
              offset: lift
                  ? const Offset(0, -2 / XkDsTokens.controlHeight)
                  : Offset.zero,
              child: Opacity(
                opacity: enabled ? 1 : XkDsTokens.disabledOpacity,
                child: face,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.expanded) {
      button = SizedBox(width: double.infinity, child: button);
    }
    return Align(
      alignment: Alignment.center,
      heightFactor: 1,
      widthFactor: widget.expanded ? null : 1,
      child: button,
    );
  }
}
