// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'drawer_rail.dart';
import 'drawer_rail_controller.dart';
import 'drawer_rail_theme.dart';

/// Lays a [DrawerRail] out beside [body] — and on a narrow screen, opens its
/// panel *over* the body rather than squeezing it.
///
/// From [overlayBelowWidth] up, this is the usual [Row]: the drawer, then
/// the body. Narrower, on a phone, the rail keeps its place beside the body,
/// but the expanded panel floats over it with a scrim behind, as a modal
/// drawer does; a tap on the scrim, or Escape inside the drawer, collapses
/// it again. In a [Row], a 300 px panel on a 390 px phone left the body a
/// sliver 90 px wide.
///
/// A peek on hover opens over the body without the scrim: it closes by
/// itself when the pointer leaves.
///
/// ```dart
/// Scaffold(
///   body: DrawerRailLayout(
///     drawer: DrawerRail(controller: controller, entries: entries),
///     body: const Content(),
///   ),
/// );
/// ```
class DrawerRailLayout extends StatefulWidget {
  /// Lays out [drawer] beside [body].
  const DrawerRailLayout({
    super.key,
    required this.drawer,
    required this.body,
    this.overlayBelowWidth = 600,
    this.scrimColor = const Color(0x52000000),
  });

  /// The drawer. Its controller and theme drive the layout.
  final DrawerRail drawer;

  /// The page beside the drawer.
  final Widget body;

  /// Below this width, the expanded panel opens over [body] instead of
  /// beside it. Defaults to `600`, where Material's compact window size
  /// class ends. `0` never overlays.
  final double overlayBelowWidth;

  /// The scrim over [body] while the panel is open over it.
  final Color scrimColor;

  @override
  State<DrawerRailLayout> createState() => _DrawerRailLayoutState();
}

class _DrawerRailLayoutState extends State<DrawerRailLayout> {
  /// Keeps the drawer's state — a search being typed, say — when the width
  /// crosses the breakpoint, as a phone does turning sideways, and the drawer
  /// moves between the row and the stack.
  final _drawerKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final drawer = KeyedSubtree(key: _drawerKey, child: widget.drawer);
    final body = widget.body;
    final app = Theme.of(context);
    final theme = (widget.drawer.theme ??
            app.extension<DrawerRailTheme>() ??
            const DrawerRailTheme())
        .resolve(
      app.colorScheme,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    );
    // The same order a Row gives them: the drawer first, unless it is on the
    // right.
    final onRight = theme.position == DrawerRailPosition.right;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= widget.overlayBelowWidth) {
          final content = Expanded(child: body);
          return Row(children: onRight ? [content, drawer] : [drawer, content]);
        }
        final controller = widget.drawer.controller;
        void close() => controller.setCollapsed(true);
        return Stack(
          children: [
            // The body keeps the rail's width beside it whatever the panel
            // does, so opening the panel never reflows the page. While the
            // panel is open over it, the keyboard cannot reach it either: a
            // modal keeps Tab from landing on what the scrim hides.
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: onRight ? 0 : theme.railWidth,
                end: onRight ? theme.railWidth : 0,
              ),
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, child) => ExcludeFocus(
                  excluding: _open(controller),
                  child: child!,
                ),
                child: body,
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final open = _open(controller);
                return IgnorePointer(
                  ignoring: !open,
                  child: ExcludeSemantics(
                    excluding: !open,
                    child: AnimatedOpacity(
                      opacity: open ? 1 : 0,
                      duration: theme.animationDuration,
                      curve: theme.animationCurve,
                      child: ModalBarrier(
                        color: widget.scrimColor,
                        onDismiss: close,
                        semanticsLabel: widget.drawer.labels.collapseTooltip,
                      ),
                    ),
                  ),
                );
              },
            ),
            PositionedDirectional(
              start: onRight ? null : 0,
              end: onRight ? 0 : null,
              top: 0,
              bottom: 0,
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): close,
                },
                child: drawer,
              ),
            ),
          ],
        );
      },
    );
  }

  /// Whether the panel is pinned open over the body. A peek closes by itself,
  /// and a scrim flashing under a passing pointer would only distract.
  static bool _open(DrawerRailController controller) =>
      !controller.railCollapsed && !controller.hoverPeeking;
}
