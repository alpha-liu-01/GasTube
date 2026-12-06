import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Keys a TV remote or game pad sends for "OK".
///
/// Added on top of [WidgetsApp.defaultShortcuts] so every focusable widget can
/// be activated with the centre button of a Fire TV / Android TV remote.
Map<ShortcutActivator, Intent> get tvShortcuts => <ShortcutActivator, Intent>{
      ...WidgetsApp.defaultShortcuts,
      const SingleActivator(LogicalKeyboardKey.select): const ActivateIntent(),
      const SingleActivator(LogicalKeyboardKey.enter): const ActivateIntent(),
      const SingleActivator(LogicalKeyboardKey.numpadEnter):
          const ActivateIntent(),
      const SingleActivator(LogicalKeyboardKey.gameButtonA):
          const ActivateIntent(),
    };

/// Sent by the remote's menu key (☰ on Fire TV). Maps to long press.
class TvMenuIntent extends Intent {
  const TvMenuIntent();
}

/// Makes a touch-only tap target reachable with a D-pad.
///
/// The child gets a focus node, OK/Enter calls [onActivate], the menu key
/// calls [onMenu], and a ring is drawn while the item has keyboard focus.
/// Nothing changes for touch input: the ring only shows in keyboard
/// highlight mode, and the widget tree keeps the same shape focused or not.
class TvFocusable extends StatefulWidget {
  const TvFocusable({
    super.key,
    required this.child,
    this.onActivate,
    this.onMenu,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  final Widget child;
  final VoidCallback? onActivate;
  final VoidCallback? onMenu;
  final BorderRadius borderRadius;

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
  bool _highlighted = false;

  static const _menuShortcuts = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.contextMenu): TvMenuIntent(),
  };

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onActivate != null || widget.onMenu != null;
    final color = Theme.of(context).colorScheme.primary;
    return FocusableActionDetector(
      enabled: enabled,
      shortcuts: widget.onMenu != null ? _menuShortcuts : null,
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            (widget.onActivate ?? widget.onMenu)?.call();
            return null;
          },
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) {
            (widget.onActivate ?? widget.onMenu)?.call();
            return null;
          },
        ),
        if (widget.onMenu != null)
          TvMenuIntent: CallbackAction<TvMenuIntent>(
            onInvoke: (_) {
              widget.onMenu?.call();
              return null;
            },
          ),
      },
      onShowFocusHighlight: (value) {
        if (value != _highlighted) setState(() => _highlighted = value);
      },
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: _highlighted
            ? BoxDecoration(
                borderRadius: widget.borderRadius,
                border: Border.all(color: color, width: 3),
              )
            : const BoxDecoration(),
        child: widget.child,
      ),
    );
  }
}

/// [GestureDetector] replacement for simple tap targets that also works with
/// a TV remote. Accepts the subset of GestureDetector arguments the app uses
/// for cards, chips and icon buttons.
class TvTap extends StatelessWidget {
  const TvTap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.behavior,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  final Widget child;
  final GestureTapCallback? onTap;
  final GestureLongPressCallback? onLongPress;
  final HitTestBehavior? behavior;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      onActivate: onTap,
      onMenu: onLongPress,
      borderRadius: borderRadius,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        behavior: behavior,
        child: child,
      ),
    );
  }
}
