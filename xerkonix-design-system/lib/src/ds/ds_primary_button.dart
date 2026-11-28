import 'package:flutter/material.dart';

import 'ds_app_surface.dart';
import 'ds_tokens.dart';
import 'ds_type.dart';

/// DS `.btn.btn-primary` role + states.
///
/// Light/dark values come from `ds/tokens.css` `--primary-*`.
/// Hover `translateY(-2px)`, `:active` `translateY(0)` (hover chrome stays),
/// focus-visible outline 3 / offset 4 (no layout growth), disabled 40%,
/// flat monochrome fill. `min-height` 46, not a fixed
/// height — text scale / wrap can grow. Not CosentioRaise.sm.
///
/// Inside an emphasis-dark band ([XkDsEmphasisDark]) the face inverts
/// through the dark token block (`--primary-base` / `--primary-text`) — web
/// `.app-canvas-focus .btn-primary` / `.app-footer .btn-primary`.
class XkDsPrimaryButton extends StatefulWidget {
  const XkDsPrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.expanded = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool expanded;

  @override
  State<XkDsPrimaryButton> createState() => _XkDsPrimaryButtonState();
}

class _XkDsPrimaryButtonState extends State<XkDsPrimaryButton> {
  bool _hover = false;
  bool _focus = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final XkDsTokens t = XkDsTokens.of(Theme.of(context).brightness);
    final bool enabled = widget.onPressed != null;
    final bool hover = _hover && enabled;
    final bool pressed = _pressed && enabled;
    final bool lifted = hover && !pressed;
    final Color base = t.primaryBase;
    final Color hoverFill = t.primaryHoverTop;
    final Color label = t.primaryText;
    final Color ring = t.focusRing;
    final Color fill = hover ? hoverFill : base;

    Widget face = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: XkDsTokens.controlHeight,
      ),
      child: DecoratedBox(
        key: const ValueKey<String>('xk-ds-primary-fill'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(XkDsTokens.controlRadius),
          border: Border.all(color: fill),
          color: fill,
          boxShadow: const <BoxShadow>[],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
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

    // CSS outline: 3px / offset 4px. Paints outside; does not grow layout.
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
                key: const ValueKey<String>('xk-ds-primary-focus-ring'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    XkDsTokens.controlRadius + outset,
                  ),
                  border: Border.all(
                    color: ring,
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
              key: ValueKey<String>(
                pressed
                    ? 'xk-ds-primary-lift-active'
                    : lifted
                    ? 'xk-ds-primary-lift-hover'
                    : 'xk-ds-primary-lift-rest',
              ),
              duration: XkDsTokens.motion,
              curve: XkDsTokens.ease,
              offset: lifted
                  ? const Offset(0, -2 / XkDsTokens.controlHeight)
                  : Offset.zero,
              child: Opacity(
                key: const ValueKey<String>('xk-ds-primary-opacity'),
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
