import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show kIsWeb;
// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'animated_press_card.dart';
import 'drawer_model.dart';
import 'drawer_rail_controller.dart';
import 'drawer_rail_labels.dart';
import 'drawer_rail_theme.dart';

part 'drawer_rail_shell_bar.dart';

/// Signature for building the optional header/footer of a [DrawerRail].
///
/// [collapsed] is `true` when the drawer is showing the narrow icon rail, so
/// the builder can return a compact variant (for example an avatar only)
/// instead of the full-width content.
typedef DrawerRailSlotBuilder = Widget Function(
  BuildContext context,
  bool collapsed,
);

/// The button in the drawer's header that collapses and expands it.
enum DrawerCollapseButton {
  /// No button: the app collapses the drawer itself, through the controller.
  none,

  /// A chevron that toggles between the panel and the rail. The default.
  toggle,

  /// One button that opens the mode menu — [DrawerRailMode.expanded],
  /// [DrawerRailMode.collapsed] or [DrawerRailMode.expandOnHover] — with the
  /// current mode checked.
  menu,

  /// The [toggle] chevron, which also opens the mode menu on a right-click or
  /// a long press, and on Shift+F10 or the context-menu key from the keyboard.
  toggleWithContextMenu,

  /// The [toggle] chevron with a small arrow in its corner that opens the
  /// mode menu. The arrow shows while the pointer is over the button or the
  /// arrow has keyboard focus; a long press opens the menu too, for touch
  /// screens, which have no hover.
  toggleWithArrow,
}

/// A collapsible side navigation drawer.
///
/// It has two states, both themed by the ambient app theme rather than a fixed
/// palette:
///
/// * an **expanded panel** with an optional search field, uppercase section
///   labels, a selected pill, badges and inline-expandable groups; and
/// * a narrow **icon rail** where groups open as flyout menus.
///
/// State (collapsed, selection, expanded groups) lives in a
/// [DrawerRailController] you own, so the widget has no dependency on any
/// state-management package. Styling comes from an optional [DrawerRailTheme],
/// and user-facing strings from [DrawerRailLabels].
///
/// ```dart
/// DrawerRail(
///   controller: _controller,
///   entries: [
///     const DrawerSection('MENU'),
///     DrawerLink(
///       id: 'dashboard',
///       icon: Icons.dashboard_outlined,
///       label: 'Dashboard',
///       onTap: (context) => _open(const DashboardPage()),
///     ),
///   ],
/// );
/// ```
///
/// See also:
///
///  * [DrawerRailController], which holds the mutable state.
///  * [DrawerRailTheme], for visual customization.
///  * [DrawerEntry] and its subtypes, which describe the content.
class DrawerRail extends StatefulWidget {
  /// Creates a collapsible navigation drawer.
  const DrawerRail({
    super.key,
    required this.controller,
    required this.entries,
    this.theme,
    this.labels = const DrawerRailLabels(),
    this.showSearch = true,
    this.collapseButton = DrawerCollapseButton.toggle,
    @Deprecated('Use collapseButton: DrawerCollapseButton.none.')
    this.showCollapseButton = true,
    this.showFooterDivider = true,
    this.headerBuilder,
    this.footerBuilder,
    this.footerEntries = const [],
    this.searchDecoration,
    this.selectOnTap = true,
  });

  /// Holds and mutates the drawer's runtime state. Must be kept alive by the
  /// caller and disposed when no longer needed.
  final DrawerRailController controller;

  /// The declarative content: sections, links and expandable groups, in order.
  final List<DrawerEntry> entries;

  /// Visual configuration. When `null`, the drawer uses the [DrawerRailTheme]
  /// registered in [ThemeData.extensions]
  /// (`Theme.of(context).extension<DrawerRailTheme>()`), and failing that the
  /// defaults, derived from the ambient [ColorScheme].
  final DrawerRailTheme? theme;

  /// User-facing strings (search hint, tooltips, empty state). English by
  /// default.
  final DrawerRailLabels labels;

  /// Whether to show the built-in search field / rail search button.
  final bool showSearch;

  /// The button in the header that collapses and expands the drawer: a
  /// toggle (the default), one of three that also offer the mode menu, or
  /// none. See [DrawerCollapseButton].
  ///
  /// The mode menu writes [DrawerRailController.mode]; persist that to keep
  /// the user's choice.
  final DrawerCollapseButton collapseButton;

  /// Whether to show the built-in collapse/expand toggle button.
  ///
  /// `false` hides whatever [collapseButton] asks for.
  @Deprecated('Use collapseButton: DrawerCollapseButton.none.')
  final bool showCollapseButton;

  /// Whether to draw a divider above the footer. Defaults to `true`.
  final bool showFooterDivider;

  /// Optional content shown above the search field (for example a user
  /// profile). Rebuilt whenever the collapsed state changes.
  final DrawerRailSlotBuilder? headerBuilder;

  /// Optional content shown below the menu, separated by a divider (for example
  /// a dark-mode toggle or a sign-out button).
  final DrawerRailSlotBuilder? footerBuilder;

  /// Entries pinned to the bottom of the drawer, below the scrolling menu and
  /// above the footer — settings, help, a "create" action — drawn and
  /// collapsed exactly like [entries]. A divider sets them apart. Empty by
  /// default.
  final List<DrawerEntry> footerEntries;

  /// Overrides the decoration of the built-in search field. When null, a
  /// filled, rounded field derived from the theme is used. The controller's
  /// hint and clear button are applied on top, so you rarely need to set the
  /// hint or suffix here.
  final InputDecoration? searchDecoration;

  /// Whether tapping a link selects it before running its `onTap`. Defaults to
  /// `true`.
  ///
  /// Set it to `false` when the app drives the selection itself — from the
  /// current route, typically, by calling [DrawerRailController.select] as the
  /// location changes. Selecting on tap fights that: a link that pushes a
  /// route marks itself in the menu of the screen underneath, which stays
  /// mounted below the new one and is still showing the wrong item once the
  /// user comes back.
  final bool selectOnTap;

  @override
  State<DrawerRail> createState() => _DrawerRailState();
}

class _DrawerRailState extends State<DrawerRail>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';

  // Hover state. Every timer here is cancelled in dispose and every callback
  // bails out when the state is gone, so a pointer leaving right as the drawer
  // is torn down can never call setState on a dead State.
  Timer? _peekTimer;
  Timer? _linkTimer;

  /// Closes the inline groups hover opened, once the pointer has left the
  /// drawer.
  Timer? _hoverGroupsTimer;

  // Groups and flyouts get a timer *per id*. A single shared timer used to lose
  // the pending close of the group the pointer had just left the moment it
  // entered the next one, stranding the first one open.
  final _groupTimers = <String, Timer>{};
  final _menuTimers = <String, Timer>{};

  /// The groups hover opened. Only these are closed again when the pointer
  /// leaves — a group the user opened by clicking stays open.
  ///
  /// A set rather than a single id: sweeping across several groups can leave
  /// more than one of them mid-close at the same time.
  final _hoverOpenedGroupIds = <String>{};

  /// The rail flyouts hover opened — the flyout counterpart of
  /// [_hoverOpenedGroupIds]. Only these close again when the pointer leaves.
  final _hoverOpenedMenuIds = <String>{};

  /// One [MenuController] per group id, so the flyout can be driven from both
  /// the rail button and the menu panel.
  final _menuControllers = <String, MenuController>{};

  /// The last *pinned* collapsed state seen, so the search can be cleared on
  /// the edge rather than on every notification.
  late bool _wasPinnedCollapsed;

  /// The last [DrawerRailController.hoverHeld] seen, so a release can be told
  /// apart from every other notification.
  late bool _wasHeld;

  /// Whether the pointer is over the drawer right now.
  bool _pointerInside = false;

  /// Whether a hover close was put off — by a focused search field or by
  /// [DrawerRailController.hoverHeld] — so it can run once nothing holds the
  /// drawer any more. Only a close that really was put off runs: a keyboard
  /// user tabbing out of the field, with the pointer never having left the
  /// drawer (or never been on it), must not close anything.
  bool _closeDeferred = false;

  /// Whether the panel is open only because the rail's search button opened
  /// it.
  bool _searchPeek = false;

  /// The theme of the last build, for the deferred close, which runs outside
  /// of one.
  ResolvedDrawerRailTheme? _lastTheme;

  /// Whether hover opened the rail as of the last build, so switching it off
  /// can be told apart from it being off all along.
  bool _lastHoverRail = false;

  /// Whether leaving the drawer hid a panel left open, as of the last build.
  bool _lastAutoHide = false;

  /// How far the drawer is between the rail (0) and the panel (1), animated
  /// whenever [DrawerRailController.railCollapsed] flips.
  ///
  /// The panel stays on screen for the whole of a collapse, every part of it
  /// easing towards the shape it has in the rail — items narrowing into rail
  /// buttons, labels fading, captions thinning to dividers — and the rail only
  /// takes over once the two match. Swapping straight to the rail, as the
  /// drawer used to, dropped every label at once and jolted each item below
  /// the header or a section by the difference in height.
  late final AnimationController _expansion;

  /// The value [_expansion] is heading for.
  late double _expansionTarget;

  /// Whether the last build drew the rail's own buttons, rather than the
  /// panel still easing into the rail's shape.
  bool _railTreeShown = false;

  /// The widths of a row of items in the rail and in the panel — the drawer's
  /// width less the content padding and the safe-area inset — as of the last
  /// build.
  double _railRow = 0;
  double _panelRow = 0;

  @override
  void initState() {
    super.initState();
    _expansionTarget = widget.controller.railCollapsed ? 0 : 1;
    _expansion = AnimationController(vsync: this, value: _expansionTarget);
    _wasPinnedCollapsed = widget.controller.collapsed;
    _wasHeld = widget.controller.hoverHeld;
    widget.controller.addListener(_onControllerChanged);
    _searchFocus.addListener(_runDeferredClose);
  }

  /// Whether something is keeping the drawer open against hover: someone
  /// typing in the search field, or the app holding it via
  /// [DrawerRailController.setHoverHold].
  bool get _heldOpen => _searchFocus.hasFocus || _controller.hoverHeld;

  /// Runs the hover close that [_onDrawerHover] put off, once nothing holds the
  /// drawer open any more and the pointer is still away.
  void _runDeferredClose() {
    final theme = _lastTheme;
    if (!mounted || theme == null || !_closeDeferred) return;
    if (_pointerInside || _heldOpen) return;
    _closeDeferred = false;
    _onDrawerHover(false, theme);
  }

  /// Drops a running search when the user pins the drawer collapsed, and runs
  /// a close put off by [DrawerRailController.setHoverHold] once released.
  ///
  /// The search field is not on screen in the rail, so a query left running
  /// there would silently filter the panel the next time it is expanded, with
  /// nothing on screen to explain the missing entries. A hover peek or
  /// auto-hide is deliberately *not* treated as collapsing: those are transient
  /// and must not throw away what someone typed.
  void _onControllerChanged() {
    _syncExpansion();
    final held = _controller.hoverHeld;
    if (held != _wasHeld) {
      _wasHeld = held;
      if (!held) _runDeferredClose();
    }
    final pinned = widget.controller.collapsed;
    if (pinned == _wasPinnedCollapsed) return;
    _wasPinnedCollapsed = pinned;
    if (pinned && _query.isNotEmpty) _clearSearch();
  }

  void _clearSearch() {
    _searchController.clear();
    if (mounted) setState(() => _query = '');
  }

  /// Sets [_expansion] off towards the shape the controller now asks for.
  void _syncExpansion() {
    final target = _controller.railCollapsed ? 0.0 : 1.0;
    if (target == _expansionTarget) return;
    _expansionTarget = target;
    final theme = _lastTheme;
    if (theme == null || theme.animationDuration == Duration.zero) {
      _expansion.value = target;
      return;
    }
    _expansion.animateTo(
      target,
      duration: theme.animationDuration,
      curve: theme.animationCurve,
    );
  }

  /// Whether the collapsed rail opens while the pointer is over it: the
  /// user's [DrawerRailController.mode] once there is one, and
  /// [DrawerRailTheme.railTrigger] until then.
  bool _hoverRail(ResolvedDrawerRailTheme theme) => switch (_controller.mode) {
        null => theme.railTrigger == DrawerActivationMode.hover,
        final mode => mode == DrawerRailMode.expandOnHover,
      };

  @override
  void didUpdateWidget(DrawerRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.controller, oldWidget.controller)) {
      oldWidget.controller.removeListener(_onControllerChanged);
      // The old controller is being let go mid-peek just as surely as on
      // teardown, so it gets the same clean hand-back.
      _releaseHoverState(oldWidget.controller);
      widget.controller.addListener(_onControllerChanged);
      _wasPinnedCollapsed = widget.controller.collapsed;
      _wasHeld = widget.controller.hoverHeld;
      // Whatever was in flight belonged to the old controller; applied to the
      // new one it would hide or close a drawer that never opened that way.
      _searchPeek = false;
      _closeDeferred = false;
      _syncExpansion();
    }
    if (identical(widget.entries, oldWidget.entries) &&
        identical(widget.footerEntries, oldWidget.footerEntries)) {
      return;
    }
    // Entries can be rebuilt at will, so forget the per-group bookkeeping of
    // groups that no longer exist instead of growing these maps forever.
    final ids = <String>{_overflowId};
    void visit(Iterable<DrawerEntry> entries) {
      for (final e in entries) {
        if (e is DrawerGroup) {
          ids.add(e.id);
          visit(e.children);
        }
      }
    }

    visit(widget.entries);
    visit(widget.footerEntries);
    _menuControllers.removeWhere((id, _) => !ids.contains(id));
    _groupTimers.removeWhere((id, timer) {
      if (ids.contains(id)) return false;
      timer.cancel();
      return true;
    });
    _menuTimers.removeWhere((id, timer) {
      if (ids.contains(id)) return false;
      timer.cancel();
      return true;
    });
    _hoverOpenedGroupIds.removeWhere((id) => !ids.contains(id));
    _hoverOpenedMenuIds.removeWhere((id) => !ids.contains(id));
  }

  /// Fails loudly in debug builds when two entries share an id.
  ///
  /// Nothing else would: two links with one id both show as selected, and two
  /// groups with one id share an expanded flag and a [MenuController], which
  /// drives only the flyout that attached to it last.
  void _debugCheckUniqueIds() {
    assert(() {
      final seen = <String>{};
      void visit(Iterable<DrawerEntry> entries) {
        for (final e in entries) {
          if (e is! DrawerItem) continue;
          if (!seen.add(e.id)) {
            throw FlutterError(
              'DrawerRail: two entries share the id "${e.id}".',
            );
          }
          if (e is DrawerGroup) visit(e.children);
        }
      }

      visit(widget.entries);
      visit(widget.footerEntries);
      return true;
    }());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    // Hover state belongs to this widget, not to the caller. A drawer torn down
    // mid-peek used to leave the controller claiming to be peeked open for
    // good, so a controller that outlives the drawer — one hoisted above the
    // navigator, say — reported the wrong railCollapsed from then on.
    _releaseHoverState(widget.controller);
    _peekTimer?.cancel();
    _linkTimer?.cancel();
    _hoverGroupsTimer?.cancel();
    for (final timer in [..._groupTimers.values, ..._menuTimers.values]) {
      timer.cancel();
    }
    _searchController.dispose();
    _searchFocus
      ..removeListener(_runDeferredClose)
      ..dispose();
    _expansion.dispose();
    super.dispose();
  }

  /// Clears the hover state this widget left on [controller], once the frame
  /// is over.
  ///
  /// Not on the spot: this runs from [dispose] and [didUpdateWidget], where the
  /// framework has the tree locked or mid-build, and the reset notifies — so
  /// any shell that rebuilds on the controller (the usual way to size a gutter
  /// beside the drawer) threw "setState() called when widget tree was locked"
  /// the moment the drawer left the tree mid-peek.
  void _releaseHoverState(DrawerRailController controller) {
    if (!controller.hoverPeeking &&
        !controller.hoverHidden &&
        !controller.hoverHeld) {
      return;
    }
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => controller.resetHoverState())
      ..ensureVisualUpdate();
  }

  DrawerRailController get _controller => widget.controller;

  // ---- Hover ---------------------------------------------------------------

  /// Runs [action] after [delay], replacing whatever was pending on the same
  /// slot. Returns the new timer so the caller can store it.
  Timer _after(Timer? pending, Duration delay, VoidCallback action) {
    pending?.cancel();
    return Timer(delay, () {
      if (mounted) action();
    });
  }

  /// The per-id variant of [_after]: each group keeps its own slot in [timers],
  /// so a pending close for one group is never cancelled by another group's
  /// pending open.
  void _afterFor(
    Map<String, Timer> timers,
    String id,
    Duration delay,
    VoidCallback action,
  ) {
    timers[id] = _after(timers[id], delay, () {
      timers.remove(id);
      action();
    });
  }

  /// Pins the collapsed state from an explicit user action, dropping any hover
  /// peek in flight so a pending timer cannot undo the click a frame later.
  void _pinCollapsed(bool value) {
    _peekTimer?.cancel();
    _searchPeek = false;
    _controller.setCollapsed(value);
  }

  /// Opens the panel from the rail's search button for the length of a search
  /// — the transient equivalent of a hover peek — and focuses the field.
  ///
  /// It used to *pin* the panel open, so searching from a rail the user had
  /// pinned collapsed silently rewrote that preference: an app persisting
  /// [DrawerRailController.collapsed] saved "expanded" because someone looked
  /// something up.
  void _openSearchFromRail() {
    _peekTimer?.cancel();
    _searchPeek = true;
    if (_controller.railCollapsed) _controller.setHoverPeek(true);
    // The drawer can leave the tree before that frame ends (the tap
    // navigated, say), and the focus node is disposed with it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  /// Ends a search the rail's button opened — a result was chosen, or a tap
  /// landed outside the drawer — and puts back the rail the user pinned.
  void _endSearchPeek() {
    if (!_searchPeek) return;
    // An overlay the app holds the drawer open for — a header menu, say — is
    // drawn outside the drawer, so a tap inside it reads as a tap outside.
    // While held, that is not the user leaving the search.
    if (_controller.hoverHeld) return;
    _searchPeek = false;
    // Under hover, a pointer still on the drawer owns the close from here, just
    // as for a peek it opened itself.
    final theme = _lastTheme;
    if (theme != null && _hoverRail(theme) && _pointerInside) return;
    _peekTimer?.cancel();
    _controller.setHoverPeek(false);
  }

  /// (A) Pointer entering/leaving the drawer opens or closes it.
  ///
  /// Entering always reveals the panel — either by peeking a pinned-collapsed
  /// rail or by undoing a previous auto-hide. Leaving reverses whichever of the
  /// two happened, and with `railAutoCollapse` also hides a drawer the user
  /// left expanded.
  void _onDrawerHover(bool entered, ResolvedDrawerRailTheme theme) {
    _pointerInside = entered;
    if (entered) _closeDeferred = false;
    _hoverGroupsTimer?.cancel();
    if (!entered) {
      _hoverGroupsTimer =
          _after(null, theme.hoverCloseDelay, _closeHoverOpenedGroups);
    }
    if (!_hoverRail(theme)) return;
    // Someone typing in the search field, or working in an overlay the app
    // holds the drawer open for, is still using it wherever the pointer has
    // drifted: closing it pulled the field — or the menu's anchor — out from
    // under them. The close waits until nothing holds the drawer instead.
    if (!entered && _heldOpen) {
      _peekTimer?.cancel();
      _closeDeferred = true;
      return;
    }
    final pinnedOpen = !_controller.collapsed;
    if (!entered && pinnedOpen && !theme.railAutoCollapse) return;

    // More is at stake when closing a panel the user pinned open, so that exit
    // waits longer than an ordinary peek's.
    final delay = entered
        ? theme.hoverOpenDelay
        : (pinnedOpen ? theme.hoverAutoCollapseDelay : theme.hoverCloseDelay);

    _peekTimer = _after(_peekTimer, delay, () {
      if (entered) {
        // A peek, over a hidden panel too: the page beside it stays put.
        if (_controller.railCollapsed) _controller.setHoverPeek(true);
        return;
      }
      // Hover has closed it, so a search the rail button opened is over too.
      _searchPeek = false;
      _controller.setHoverPeek(false);
      if (pinnedOpen) _controller.setHoverHidden(true);
    });
  }

  /// Closes every group hover opened and forgets them. A group the user clicked
  /// open is left alone.
  void _closeHoverOpenedGroups() {
    if (_hoverOpenedGroupIds.isEmpty) return;
    for (final id in _hoverOpenedGroupIds.toList()) {
      _groupTimers.remove(id)?.cancel();
      _controller.setGroupExpanded(id, false);
    }
    _hoverOpenedGroupIds.clear();
  }

  /// (C) Pointer entering/leaving an inline group in the expanded panel.
  ///
  /// Only the drawer's exit closes what hover opened: a group closing behind
  /// the pointer pulled the rows below it up, and the still pointer landed on
  /// the next group, which opened in turn. For the same reason a hover open
  /// keeps the other groups open, accordion or not.
  void _onGroupHover(
    bool entered,
    DrawerGroup group,
    ResolvedDrawerRailTheme theme,
  ) {
    if (theme.groupTrigger != DrawerActivationMode.hover) return;
    if (!entered) {
      _groupTimers.remove(group.id)?.cancel();
      return;
    }
    _afterFor(_groupTimers, group.id, theme.hoverOpenDelay, () {
      if (_controller.isGroupExpanded(group.id)) return;
      _hoverOpenedGroupIds.add(group.id);
      _controller.setGroupExpanded(
        group.id,
        true,
        ancestors: _controller.expandedGroups,
      );
    });
  }

  /// (B) Pointer entering/leaving a rail group button or its flyout panel. The
  /// close is delayed so crossing the gap from button to overlay — which fires
  /// an exit — does not slam the menu shut.
  void _onMenuHover(
    bool entered,
    String id,
    MenuController menu,
    ResolvedDrawerRailTheme theme, {
    required bool hasItems,
  }) {
    if (theme.groupTrigger != DrawerActivationMode.hover) return;
    _afterFor(
      _menuTimers,
      id,
      entered ? theme.hoverOpenDelay : theme.hoverCloseDelay,
      () {
        if (entered) {
          if (menu.isOpen) return;
          final opened = _openMenu(id, menu, hasItems: hasItems);
          if (opened) _hoverOpenedMenuIds.add(id);
        } else if (_hoverOpenedMenuIds.remove(id)) {
          // Only what hover opened, as with inline groups: a flyout the user
          // clicked open used to slam shut the moment the pointer left it.
          menu.close();
        }
      },
    );
  }

  /// Pointer entering/leaving a submenu of the open rail flyout, which counts
  /// as being in that flyout. Only one is open at a time (see [_openMenu]).
  void _onSubmenuHover(bool entered, ResolvedDrawerRailTheme theme) {
    for (final MapEntry(key: id, value: menu) in _menuControllers.entries) {
      if (menu.isOpen) _onMenuHover(entered, id, menu, theme, hasItems: true);
    }
  }

  /// Opens [menu] and shuts every other flyout at once, so sliding down the
  /// rail never leaves a trail of overlays hanging over the app. Returns
  /// whether it opened anything.
  ///
  /// A group with no children opens nothing: an empty flyout is a bare sliver
  /// of surface that the user then has to dismiss. Nor does a drawer that has
  /// left the rail: the button went with it, and a hover open still counting
  /// down threw opening a menu with no anchor.
  bool _openMenu(
    String groupId,
    MenuController menu, {
    required bool hasItems,
  }) {
    // The rail's buttons are only there once the panel has finished turning
    // into it.
    if (!hasItems || !_controller.railCollapsed || !_railTreeShown) {
      return false;
    }
    for (final entry in _menuControllers.entries) {
      if (entry.key == groupId) continue;
      _menuTimers.remove(entry.key)?.cancel();
      _hoverOpenedMenuIds.remove(entry.key);
      if (entry.value.isOpen) entry.value.close();
    }
    // The rail button's tooltip is shown by then, under the pointer, and would
    // sit on top of the flyout opening beside it.
    Tooltip.dismissAllToolTips();
    menu.open();
    return true;
  }

  /// (D) Pointer resting on a link activates it, navigation included.
  void _onLinkHover(
    bool entered,
    DrawerLink link,
    ResolvedDrawerRailTheme theme,
  ) {
    if (theme.linkTrigger != DrawerActivationMode.hover) return;
    _linkTimer?.cancel();
    // Leaving only ever cancels: a link that was not dwelled on long enough
    // must not fire on the way out.
    if (!entered) return;
    _linkTimer = _after(null, theme.hoverSelectDelay, () => _open(link));
  }

  /// Diacritic-insensitive `contains`, so "acao" matches "Ação".
  ///
  /// On the trimmed query: a phone keyboard's suggestion strip inserts the
  /// word followed by a space, and "Settings " used to find nothing.
  bool _matches(String text) {
    final query = _query.trim();
    if (query.isEmpty) return true;
    String norm(String s) {
      s = s.toLowerCase();
      // One letter for one letter: ß, æ, œ would need two and are left out.
      const from = 'áàâãäåăąçćčďéèêëěęğíìîïłľĺñńňóòôõöøőřŕśšşșťţțúùûüůűýÿźżž';
      const to = 'aaaaaaaacccdeeeeeegiiiilllnnnooooooorrsssstttuuuuuuyyzzz';
      final b = StringBuffer();
      for (final ch in s.split('')) {
        // A combining accent, as in decomposed text ("a" + U+0303): dropped.
        final unit = ch.codeUnitAt(0);
        if (unit >= 0x300 && unit <= 0x36f) continue;
        final i = from.indexOf(ch);
        b.write(i >= 0 ? to[i] : ch);
      }
      return b.toString();
    }

    return norm(text).contains(norm(query));
  }

  /// The destinations a search offers, flattened: links, and groups that
  /// navigate. Sections and the headers of plain groups are dropped.
  List<DrawerItem> _searchResults() {
    final matches = <DrawerItem>[];
    void visit(Iterable<DrawerEntry> entries, {required bool all}) {
      for (final e in entries) {
        switch (e) {
          case DrawerSection():
            break;
          case DrawerLink():
            if (all || _matches(e.label)) matches.add(e);
          case DrawerGroup():
            // A group that matches by its own name offers everything inside
            // it: searching "Reports" used to come back empty unless a child
            // happened to carry the word too.
            final hit = all || _matches(e.label);
            if (hit && e.onTap != null) matches.add(e);
            visit(e.children, all: hit);
        }
      }
    }

    visit(widget.entries, all: false);
    visit(widget.footerEntries, all: false);
    return matches;
  }

  @override
  Widget build(BuildContext context) {
    // Here rather than in didUpdateWidget, whose throw leaves a broken tree.
    _debugCheckUniqueIds();
    final scheme = Theme.of(context).colorScheme;
    // Honour the platform's "reduce motion" setting: durations collapse to
    // zero, so the drawer snaps rather than slides.
    final theme = (widget.theme ??
            Theme.of(context).extension<DrawerRailTheme>() ??
            const DrawerRailTheme())
        .resolve(
      scheme,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    );
    // Only hover ends a peek or an auto-hide, so switching it off mid-way left
    // the drawer stuck the way the pointer last left it. After the frame: the
    // reset notifies, and an app shell listening to the controller may build.
    final hoverRail = _hoverRail(theme);
    final autoHide = hoverRail && theme.railAutoCollapse;
    if (_lastHoverRail && !hoverRail) {
      _peekTimer?.cancel();
      _closeDeferred = false;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller
          ..setHoverPeek(false)
          ..setHoverHidden(false);
      });
    } else if (_lastAutoHide && !autoHide) {
      // Likewise "close on exit": the panel it hid stayed hidden.
      _peekTimer?.cancel();
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller.setHoverHidden(false);
        // A peek over the panel it hid is the pinned panel itself now.
        if (!_controller.collapsed) _controller.setHoverPeek(false);
      });
    }
    _lastHoverRail = hoverRail;
    _lastAutoHide = autoHide;
    _lastTheme = theme;

    final onRight = theme.position == DrawerRailPosition.right;
    final direction = Directionality.of(context);
    final safe = MediaQuery.paddingOf(context);
    final rowInset = theme.contentPadding.resolve(direction).horizontal +
        (onRight ? safe.right : safe.left);

    // v1 only slides its width, so its content is built once per change of
    // state, not on every frame of the animation; the width rebuilds alone.
    return ListenableBuilder(
      listenable: theme.fluid
          ? Listenable.merge([_controller, _expansion])
          : _controller,
      builder: (context, _) {
        // The target state: what the header and footer are built for, and
        // what the controller reports.
        final collapsed = _controller.railCollapsed;
        // v1 swaps to the target shape at once, as it always has, and only
        // the width slides. Fluid designs keep the panel until it has finished
        // turning into the rail, every part of it easing into the rail's shape.
        final v = theme.fluid ? _expansion.value : (collapsed ? 0.0 : 1.0);
        // Only once settled: a bouncing curve touches 0 more than once.
        final railTree =
            collapsed && v == 0 && !(theme.fluid && _expansion.isAnimating);
        _railTreeShown = railTree;
        final panelWidth = _panelWidth(theme);
        _railRow = theme.railWidth - rowInset;
        _panelRow = panelWidth - rowInset;

        // A tap anywhere else ends a search the rail's button opened.
        final drawer = TapRegion(
          onTapOutside: (_) => _endSearchPeek(),
          child: MouseRegion(
            // The drawer's own chrome is inert, so the pointer reverts to an
            // arrow the moment it leaves an item instead of carrying the hand
            // cursor across the background.
            cursor: theme.inertCursor,
            onEnter: (_) => _onDrawerHover(true, theme),
            onExit: (_) => _onDrawerHover(false, theme),
            child: AnimatedBuilder(
              animation: _expansion,
              builder: (context, content) => Container(
                width: lerpDouble(
                  theme.railWidth,
                  panelWidth,
                  _expansion.value,
                ),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: theme.backgroundColor,
                  borderRadius: onRight
                      ? BorderRadius.horizontal(
                          left: Radius.circular(theme.borderRadius),
                        )
                      : BorderRadius.horizontal(
                          right: Radius.circular(theme.borderRadius),
                        ),
                  boxShadow: theme.shadow,
                ),
                child: content,
              ),
              // Lay content out at the width of the shape it is in, whatever
              // the animating container width, so the tween never squeezes it
              // (no mid-animation ellipsis, no items sliding sideways); the
              // container clips the reveal. `minWidth: 0` is what makes that
              // true — without it the tight width of the animating container is
              // inherited as a floor and the content is laid out at the
              // animating width after all, then centred.
              child: OverflowBox(
                alignment:
                    onRight ? Alignment.centerRight : Alignment.centerLeft,
                minWidth: 0,
                maxWidth: double.infinity,
                child: SizedBox(
                  width: railTree ? theme.railWidth : panelWidth,
                  child: Material(
                    type: MaterialType.transparency,
                    // Only the outer edge touches the screen's edge. Honouring
                    // the inset on the inner one too — a landscape notch on the
                    // far side, say — knocked the rail icons off centre in a
                    // rail barely wider than the inset itself.
                    child: SafeArea(
                      left: !onRight,
                      right: onRight,
                      // Navigation is not text to be copied. Under an app-wide
                      // SelectionArea, a drag across the drawer used to leave a
                      // selection highlight trailing over every label.
                      child: SelectionContainer.disabled(
                        child: CustomMultiChildLayout(
                          delegate: _DrawerLayout(),
                          children: [
                            LayoutId(
                              id: _Slot.head,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildHeader(collapsed, theme, panelWidth),
                                  if (widget.showSearch)
                                    _buildSearch(railTree, v, theme),
                                ],
                              ),
                            ),
                            LayoutId(
                              id: _Slot.menu,
                              child: _buildMenu(railTree, v, theme),
                            ),
                            LayoutId(
                              id: _Slot.foot,
                              child: _buildFoot(
                                collapsed,
                                railTree,
                                v,
                                theme,
                                panelWidth,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        // In a hover rail the peek opens before a tooltip would have faded
        // in: shown at once, as Material does, it flashed on every peek.
        return TooltipTheme(
          data: TooltipTheme.of(context).copyWith(
            waitDuration:
                railTree && _hoverRail(theme) ? theme.hoverOpenDelay * 2 : null,
          ),
          child: drawer,
        );
      },
    );
  }

  /// How far the labels have faded in for an expansion of [v]: they wait for
  /// the panel to open up a little before they appear, and are gone early on
  /// the way back.
  static double _labelFade(double v) =>
      const Interval(0.35, 1, curve: Curves.easeOut).transform(v);

  /// The panel's width: [DrawerRailTheme.expandedWidth], or with
  /// [DrawerRailTheme.dynamicWidth] the width of the widest entry, up to that.
  double _panelWidth(ResolvedDrawerRailTheme theme) {
    if (!theme.dynamicWidth) return theme.expandedWidth;
    // shortcut: measures every label on every build, each frame of the width
    // animation included; cache it per entries and theme if a long menu ever
    // shows up in a profile.
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final base = DefaultTextStyle.of(context).style;
    double measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: base.merge(style)),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final item = theme.itemPadding.resolve(direction).horizontal;
    var widest = 0.0;
    void visit(Iterable<DrawerEntry> entries, int depth) {
      for (final e in entries) {
        switch (e) {
          case DrawerSection(:final label):
            final text = theme.sectionUppercase ? label.toUpperCase() : label;
            widest =
                math.max(widest, 16 + measure(text, theme.sectionTextStyle));
          case DrawerItem():
            var width = depth * theme.groupChildIndent +
                item +
                (e.icon == null ? 0 : theme.iconSize + theme.iconSpacing) +
                math.max(
                  measure(e.label, theme.labelTextStyle),
                  measure(e.label, theme.selectedLabelTextStyle),
                );
            final badge = e.badge?.label;
            if (badge != null) {
              width += 8 + 16 + measure(badge, theme.badgeTextStyle);
            }
            if (e is DrawerGroup) {
              width += e.onTap == null ? 24 : 32;
              visit(e.children, depth + 1);
            }
            widest = math.max(widest, width);
        }
      }
    }

    visit(widget.entries, 0);
    visit(widget.footerEntries, 0);
    final padding = theme.contentPadding.resolve(direction).horizontal;
    return (widest + padding + 1).clamp(theme.railWidth, theme.expandedWidth);
  }

  /// The drawer's outer edge, the one the rail keeps to.
  Alignment _edge(ResolvedDrawerRailTheme theme) =>
      theme.position == DrawerRailPosition.right
          ? Alignment.centerRight
          : Alignment.centerLeft;

  /// Lays [child] out at [width] against the drawer's outer edge, and eases
  /// its height when that changes.
  ///
  /// For the header and the footer, which the app builds for one shape or the
  /// other, so they switch at once, while the panel around them is still
  /// easing into shape. Kept to the outer edge at the rail's width, a rail
  /// header stays in view as the panel narrows around it, and the change in
  /// its height eases rather than jolting everything below it.
  Widget _settle(
    ResolvedDrawerRailTheme theme, {
    required double width,
    required Widget child,
  }) {
    final edge = theme.position == DrawerRailPosition.right
        ? Alignment.topRight
        : Alignment.topLeft;
    final sized = Align(
      alignment: edge,
      child: SizedBox(width: width, child: child),
    );
    // AnimatedSize cannot run at a zero duration (see _groupReveal). And v1
    // switches at once.
    if (theme.animationDuration == Duration.zero || !theme.fluid) return sized;
    return AnimatedSize(
      duration: theme.animationDuration,
      curve: theme.animationCurve,
      alignment: edge,
      child: sized,
    );
  }

  /// [rail] as it stands in the rail, for the panel to fade from or into while
  /// it changes shape: [width] wide against the outer edge, faded to
  /// [opacity], and out of focus traversal and the semantics tree.
  Widget _railGhost(
    ResolvedDrawerRailTheme theme,
    Widget rail, {
    required double width,
    required double opacity,
  }) {
    return ExcludeFocus(
      child: ExcludeSemantics(
        child: Opacity(
          opacity: opacity,
          child: Align(
            alignment: _edge(theme),
            child: SizedBox(width: width, child: Center(child: rail)),
          ),
        ),
      ),
    );
  }

  // ---- Header --------------------------------------------------------------

  Widget _buildHeader(
    bool collapsed,
    ResolvedDrawerRailTheme theme,
    double panelWidth,
  ) {
    final header = widget.headerBuilder?.call(context, collapsed);
    final button = _collapseControl(collapsed, theme);
    if (button == null && header == null) {
      // Nothing to show, but the search or the first item still needs air
      // above it — under a shell bar, say. v1 keeps 0.9's flush top.
      if (!theme.fluid) return const SizedBox.shrink();
      final padding = collapsed ? theme.railHeaderPadding : theme.headerPadding;
      return SizedBox(
        height: padding.resolve(Directionality.of(context)).top,
      );
    }

    return _settle(
      theme,
      width: collapsed ? theme.railWidth : panelWidth,
      child: Padding(
        padding: collapsed ? theme.railHeaderPadding : theme.headerPadding,
        // One Flex that turns on its side, rather than a Column swapped for a
        // Row: the header keeps its place in the tree across a collapse, so
        // whatever state it holds survives the drawer changing shape. Apps had
        // to pin a GlobalKey on a header menu because the swap tore it down —
        // and closed it — the moment a hover peek ended.
        child: Flex(
          direction: collapsed ? Axis.vertical : Axis.horizontal,
          mainAxisSize: collapsed ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Flexible(
              // Flex 0 lays the header out at its own size in the rail; in the
              // panel it takes the room left of the button.
              flex: collapsed ? 0 : 1,
              fit: FlexFit.tight,
              child: header ?? const SizedBox.shrink(),
            ),
            if (button != null) button,
          ],
        ),
      ),
    );
  }

  /// The collapse button [DrawerRail.collapseButton] asks for, or `null`.
  Widget? _collapseControl(bool collapsed, ResolvedDrawerRailTheme theme) {
    final style =
        // ignore: deprecated_member_use_from_same_package
        widget.showCollapseButton
            ? widget.collapseButton
            : DrawerCollapseButton.none;
    if (style == DrawerCollapseButton.none) return null;

    Widget toggle({VoidCallback? onLongPress}) => IconButton(
          tooltip: collapsed
              ? widget.labels.expandTooltip
              : widget.labels.collapseTooltip,
          color: theme.mutedColor,
          onLongPress: onLongPress,
          // The chevron turns over into its opposite rather than being swapped.
          icon: !theme.fluid
              ? Icon(collapsed ? theme.expandIcon : theme.collapseIcon)
              : AnimatedSwitcher(
                  duration: theme.animationDuration,
                  switchInCurve: theme.animationCurve,
                  switchOutCurve: theme.animationCurve,
                  transitionBuilder: (child, animation) => RotationTransition(
                    turns: Tween<double>(begin: 0.5, end: 1).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    collapsed ? theme.expandIcon : theme.collapseIcon,
                    key: ValueKey(collapsed),
                  ),
                ),
          onPressed: () => _pinCollapsed(!collapsed),
        );
    if (style == DrawerCollapseButton.toggle) return toggle();

    return _ModeButton(
      style: style,
      toggle: toggle,
      mode: _menuMode(_controller, hoverByDefault: _hoverRail(theme)),
      theme: theme,
      labels: widget.labels,
      color: theme.mutedColor,
      onSelect: _selectMode,
      onMenuOpenChanged: _holdForModeMenu,
    );
  }

  /// Applies a mode the user picked from the mode menu.
  void _selectMode(DrawerRailMode mode) {
    // The menu item runs this after its menu has closed, a frame later, by
    // which time the drawer may be gone.
    if (!mounted) return;
    _peekTimer?.cancel();
    _searchPeek = false;
    final theme = _lastTheme;
    // Until a mode is set the theme decides hover, and the menu showed that;
    // picking "Expanded" must not quietly turn it off for the next collapse.
    _controller.setMode(
      mode,
      expandOnHoverByDefault: theme != null && _hoverRail(theme),
    );
  }

  /// Holds a hover-opened drawer open while the mode menu is up: the menu is
  /// drawn outside the drawer, so reaching for it reads as leaving.
  void _holdForModeMenu(bool open) {
    // shortcut: takes over DrawerRailController.setHoverHold, so a hold the
    // app placed itself is released along with the menu's; count holds if an
    // app ever needs both at once.
    if (open) {
      _controller.setHoverHold(true);
      return;
    }
    // After the frame: a menu also closes while the drawer is being rebuilt or
    // torn down, and the release notifies.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.setHoverHold(false);
    });
  }

  // ---- Footer --------------------------------------------------------------

  /// Everything below the menu: the footer entries, then the footer. Scrolls
  /// as one when the window is too short for it.
  Widget _buildFoot(
    bool collapsed,
    bool railTree,
    double v,
    ResolvedDrawerRailTheme theme,
    double panelWidth,
  ) {
    final hasEntries = widget.footerEntries.isNotEmpty;
    return LayoutBuilder(
      builder: (context, constraints) {
        // A capped footer scrolls on its own, and a drag that starts on it
        // never reaches the scroll view around it. Without room to drag
        // beside it, the cap goes and the two scroll as one.
        // shortcut: takes the footer entries to be at least a rail button
        // tall; measure them if a theme with shorter ones ever matters.
        final beside = (hasEntries ? theme.railItemHeight : 0) +
            (widget.showFooterDivider ? 1 : 0);
        final cap = theme.footerMaxHeight;
        final maxHeight = cap != null && cap + beside > constraints.maxHeight
            ? double.infinity
            : cap;
        return SingleChildScrollView(
          primary: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasEntries) ...[
                Divider(height: 1, color: theme.dividerColor),
                Padding(
                  padding: theme.contentPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final e in widget.footerEntries)
                        _entry(e, railTree, v, _controller.selectedId, theme),
                    ],
                  ),
                ),
              ],
              if (widget.footerBuilder != null) ...[
                if (widget.showFooterDivider)
                  Divider(height: 1, color: theme.dividerColor),
                _buildFooter(collapsed, theme, panelWidth, maxHeight),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter(
    bool collapsed,
    ResolvedDrawerRailTheme theme,
    double panelWidth,
    double? maxHeight,
  ) {
    // A Material of its own, inside the scroll views: a ListTile's color and
    // splash, drawn on the drawer's, would show past them once it scrolls.
    Widget footer = Material(
      type: MaterialType.transparency,
      child: widget.footerBuilder!(context, collapsed),
    );
    if (maxHeight != null) {
      footer = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(child: footer),
      );
    }
    return _settle(
      theme,
      width: collapsed ? theme.railWidth : panelWidth,
      child: footer,
    );
  }

  // ---- Search --------------------------------------------------------------

  Widget _railSearch(ResolvedDrawerRailTheme theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: IconButton(
        tooltip: widget.labels.searchTooltip,
        color: theme.mutedColor,
        icon: Icon(theme.searchIcon),
        onPressed: _openSearchFromRail,
      ),
    );
  }

  Widget _buildSearch(bool railTree, double v, ResolvedDrawerRailTheme theme) {
    if (railTree) return _railSearch(theme);
    final base = widget.searchDecoration ??
        InputDecoration(
          isDense: true,
          prefixIcon: Icon(
            theme.searchIcon,
            size: theme.iconSize,
            color: theme.mutedColor,
          ),
          filled: true,
          fillColor: theme.searchFillColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(theme.itemBorderRadius),
            borderSide: BorderSide.none,
          ),
        );
    final field = Padding(
      padding: theme.searchPadding,
      // Escape clears, then leaves: a keyboard user had no other way out of a
      // search the rail's button opened.
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (_query.isNotEmpty) {
              _clearSearch();
            } else {
              _endSearchPeek();
              _searchFocus.unfocus();
            }
          },
        },
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          onChanged: (v) => setState(() => _query = v),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) {
            // With nothing typed every link matches; Enter is not a search.
            if (_query.trim().isEmpty) return;
            final first = _searchResults()
                .where((i) => i is! DrawerLink || i.enabled)
                .firstOrNull;
            if (first != null) _open(first);
          },
          // Typed text follows the labels rather than the ambient text theme,
          // which on a dark drawer in a light app came out dark on dark.
          style: TextStyle(color: theme.labelColor),
          decoration: base.copyWith(
            hintText: base.hintText ?? widget.labels.searchHint,
            hintStyle: base.hintStyle ?? TextStyle(color: theme.mutedColor),
            suffixIcon: _query.isEmpty
                ? base.suffixIcon
                : IconButton(
                    color: theme.mutedColor,
                    tooltip: widget.labels.clearSearchTooltip,
                    icon: Icon(theme.clearSearchIcon, size: 18),
                    onPressed: _clearSearch,
                  ),
          ),
        ),
      ),
    );
    // The field stays in the same place in the tree whatever the expansion, so
    // it keeps its focus across the end of the animation.
    return _Morph(
      t: v,
      rail: v < 1
          ? _railGhost(
              theme,
              _railSearch(theme),
              width: theme.railWidth,
              opacity: 1 - v,
            )
          : const SizedBox.shrink(),
      panel: Opacity(opacity: _labelFade(v), child: field),
    );
  }

  // ---- Menu ----------------------------------------------------------------

  Widget _buildMenu(bool railTree, double v, ResolvedDrawerRailTheme theme) {
    final selected = _controller.selectedId;

    // Search mode: flatten to matching links (sections/group headers dropped).
    // Only while the field is there: with showSearch turned off, a query left
    // in it filtered the panel with nothing on screen to clear it.
    if (widget.showSearch && _query.trim().isNotEmpty && !railTree) {
      final matches = _searchResults();
      if (matches.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              widget.labels.noResults,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.mutedColor),
            ),
          ),
        );
      }
      return ListView(
        padding: theme.contentPadding,
        children: [
          for (final item in matches)
            switch (item) {
              DrawerLink() =>
                _linkTile(item, selected == item.id, theme, v: v, depth: 0),
              DrawerGroup() => _tile(
                  item: item,
                  theme: theme,
                  v: v,
                  depth: 0,
                  selected: selected == item.id,
                  iconSelected: selected == item.id,
                  semanticSelected: selected == item.id,
                  onTap: () => _open(item),
                ),
            },
        ],
      );
    }

    if (railTree && theme.railOverflow == DrawerRailOverflow.menu) {
      return _railWithOverflow(selected, theme);
    }

    return ListView(
      padding: theme.contentPadding,
      children: [
        for (final e in widget.entries) _entry(e, railTree, v, selected, theme),
      ],
    );
  }

  Widget _entry(
    DrawerEntry e,
    bool railTree,
    double v,
    String? selected,
    ResolvedDrawerRailTheme theme,
  ) {
    return switch (e) {
      DrawerSection() => _section(e, railTree, v, theme),
      DrawerLink() => railTree
          ? _railLink(e, selected == e.id, theme)
          : _linkTile(e, selected == e.id, theme, v: v, depth: 0),
      DrawerGroup() => railTree
          ? _railGroup(e, selected, theme)
          : _groupTile(e, selected, theme, v: v, ancestors: const []),
    };
  }

  Widget _section(
    DrawerSection section,
    bool railTree,
    double v,
    ResolvedDrawerRailTheme theme,
  ) {
    final divider = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Divider(height: 1, color: theme.dividerColor),
    );
    if (railTree) return divider;
    final label = section.label;
    return _Morph(
      t: v,
      rail: v < 1
          ? _railGhost(theme, divider, width: _railRow, opacity: 1 - v)
          : const SizedBox.shrink(),
      panel: Opacity(
        opacity: _labelFade(v),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
          child: Text(
            theme.sectionUppercase ? label.toUpperCase() : label,
            style: theme.sectionTextStyle,
          ),
        ),
      ),
    );
  }

  // ---- Expanded tiles ------------------------------------------------------

  Widget _linkTile(
    DrawerLink link,
    bool isSelected,
    ResolvedDrawerRailTheme theme, {
    required double v,
    required int depth,
  }) {
    return _tile(
      item: link,
      theme: theme,
      v: v,
      depth: depth,
      selected: isSelected,
      iconSelected: isSelected,
      semanticSelected: isSelected,
      semanticEnabled: link.enabled,
      danger: link.danger,
      enabled: link.enabled,
      emphasized: link.emphasized,
      onTap: link.enabled ? () => _open(link) : null,
      onHover: (entered) => _onLinkHover(entered, link, theme),
    );
  }

  /// One item of the panel — a link, a group header or a search result — at
  /// expansion [v], [depth] levels into the groups.
  ///
  /// At `v == 1` it is the panel's row. Towards 0 it narrows towards the outer
  /// edge, and its padding, icon, height and margins ease into those of the
  /// item's rail button, so that at 0 the two line up exactly and the rail
  /// can take over unseen. The label and badge are laid out at their full
  /// width throughout and fade, rather than being squeezed.
  Widget _tile({
    required DrawerItem item,
    required ResolvedDrawerRailTheme theme,
    required double v,
    required int depth,
    bool selected = false,
    bool railSelected = false,
    bool iconSelected = false,
    bool? semanticSelected,
    bool? semanticEnabled,
    bool? expanded,
    bool danger = false,
    bool enabled = true,
    bool emphasized = false,
    bool flyoutMarker = false,
    VoidCallback? onTap,
    ValueChanged<bool>? onHover,
    Widget? trailing,
  }) {
    final direction = Directionality.of(context);
    final fade = _labelFade(v);

    // Icon and label are tinted separately: the icon used to take labelColor
    // too, so iconColor reached group headers and the rail but never a link in
    // the panel.
    Color iconFg;
    Color fg;
    if (selected) {
      iconFg = fg = theme.onSelectedColor;
    } else if (danger) {
      iconFg = fg = theme.errorColor;
    } else if (emphasized) {
      iconFg = fg = theme.indicatorColor;
    } else {
      iconFg = theme.iconColor;
      fg = theme.labelColor;
    }
    // A group holding the selection wears the rail button's pill until the
    // panel takes over.
    if (railSelected && !selected) {
      iconFg = Color.lerp(theme.onSelectedColor, iconFg, v)!;
    }
    // Material's disabled look: the same colors at 38 % alpha.
    if (!enabled) {
      iconFg = iconFg.withValues(alpha: 0.38);
      fg = fg.withValues(alpha: 0.38);
    }
    final Color baseColor;
    if (selected) {
      baseColor = theme.selectedColor;
    } else if (railSelected) {
      baseColor = theme.selectedColor
          .withValues(alpha: theme.selectedColor.a * (1 - v));
    } else {
      baseColor = Colors.transparent;
    }

    final padding = theme.itemPadding.resolve(direction);
    final railTile = _railRow - 2 * theme.railInset;
    final panelTile = _panelRow - depth * theme.groupChildIndent;
    final railPad = (railTile - theme.railIconSize) / 2;
    final iconData = iconSelected ? item.selectedIcon ?? item.icon : item.icon;

    Widget lead;
    if (iconData != null) {
      lead = Icon(
        iconData,
        size: lerpDouble(theme.railIconSize, theme.iconSize, v),
        color: iconFg,
      );
      final dot = _dot(item.badge, selected || railSelected, theme);
      final marker = flyoutMarker && theme.horizon;
      if ((dot != null || marker) && v < 1) {
        lead = Stack(
          clipBehavior: Clip.none,
          children: [
            lead,
            // Where the rail button puts it: 14 in from its end, 8 down.
            if (dot != null)
              PositionedDirectional(
                start: (railTile + theme.railIconSize) / 2 - 22,
                top: 8 - (theme.railItemHeight - theme.railIconSize) / 2,
                child: Opacity(opacity: 1 - fade, child: dot),
              ),
            if (marker)
              PositionedDirectional(
                start: theme.railIconSize,
                top: (theme.railIconSize - _markerSize) / 2,
                child: Opacity(
                  opacity: 1 - fade,
                  child: _flyoutMarker(iconFg),
                ),
              ),
          ],
        );
      }
    } else {
      // A text-only item: its initial stands in for the icon in the rail.
      final size = lerpDouble(theme.railIconSize, 0, v)!;
      lead = SizedBox(
        width: size,
        height: size,
        child: OverflowBox(
          maxWidth: theme.railIconSize,
          maxHeight: theme.railIconSize,
          child: Opacity(
            opacity: 1 - fade,
            child: _initial(item.label, iconFg, theme),
          ),
        ),
      );
    }

    final label = Text(
      item.label,
      maxLines: theme.wrapLabels ? null : 1,
      overflow: theme.wrapLabels ? null : TextOverflow.ellipsis,
      style: (selected ? theme.selectedLabelTextStyle : theme.labelTextStyle)
          .copyWith(color: fg),
    );
    final rest = Row(
      children: [
        Expanded(child: label),
        if (item.badge != null) _badge(item.badge!, selected, theme),
        if (trailing != null) trailing,
      ],
    );
    final restWidth = panelTile -
        padding.horizontal -
        // The outline takes room inside the padding too.
        (emphasized ? _actionBorder(theme).dimensions.horizontal : 0) -
        (iconData == null ? 0 : theme.iconSize + theme.iconSpacing);

    Widget body = _Morph(
      t: v,
      rail: SizedBox(height: theme.railItemHeight),
      panel: Container(
        padding: EdgeInsets.lerp(
          EdgeInsets.fromLTRB(railPad, padding.top, railPad, padding.bottom),
          padding,
          v,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(theme.itemBorderRadius),
          border: emphasized ? _actionBorder(theme) : null,
        ),
        child: Row(
          children: [
            lead,
            SizedBox(width: iconData == null ? 0 : theme.iconSpacing * v),
            Expanded(
              child: _Unsqueezed(
                width: restWidth,
                child: Opacity(opacity: fade, child: rest),
              ),
            ),
          ],
        ),
      ),
    );
    if (theme.horizon) {
      // Horizon marks the selected item with a bar on its leading edge as
      // well as the tint; a group holding the selection hands its rail
      // button's bar on as the panel opens.
      final bar = selected ? 1.0 : (railSelected ? 1 - v : 0.0);
      body = Stack(
        children: [
          body,
          if (bar > 0)
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              child: Opacity(opacity: bar, child: _selectionBar(theme)),
            ),
        ],
      );
    }

    final card = AnimatedPressCard(
      onTap: onTap,
      pressedScale: theme.pressedScale,
      pressAnimationDuration: theme.pressAnimationDuration,
      hoverEffect: theme.hoverEffect,
      hoverShadowColor: theme.hoverShadowColor,
      hoverHighlightColor: theme.hoverHighlightColor,
      hoverAnimationDuration: theme.hoverAnimationDuration,
      hoverAnimationCurve: theme.hoverAnimationCurve,
      clickableCursor: theme.clickableCursor,
      inertCursor: theme.inertCursor,
      focusColor: theme.focusColor,
      surfaceColor: theme.backgroundColor,
      baseColor: baseColor,
      borderRadius: BorderRadius.all(Radius.circular(theme.itemBorderRadius)),
      child: body,
    );

    // One node per item, so a screen reader reads the label, the badge and
    // the state together, as a button that says whether it is current.
    final semantic = Semantics(
      container: true,
      button: true,
      selected: semanticSelected,
      enabled: semanticEnabled,
      expanded: expanded,
      child: onHover == null
          ? card
          : MouseRegion(
              onEnter: (_) => onHover(true),
              onExit: (_) => onHover(false),
              child: card,
            ),
    );

    return Padding(
      padding: EdgeInsetsGeometry.lerp(
        EdgeInsets.symmetric(
          vertical: theme.railGap,
          horizontal: theme.railInset,
        ),
        EdgeInsetsDirectional.only(
          bottom: theme.itemGap,
          start: depth * theme.groupChildIndent,
        ),
        v,
      )!,
      child: Align(
        alignment: _edge(theme),
        child: SizedBox(
          width: lerpDouble(railTile, panelTile, v),
          child: semantic,
        ),
      ),
    );
  }

  Widget _groupTile(
    DrawerGroup group,
    String? selected,
    ResolvedDrawerRailTheme theme, {
    required double v,
    required List<String> ancestors,
  }) {
    final open = _controller.isGroupExpanded(group.id);
    final isLink = group.onTap != null;
    final self = isLink && selected == group.id;
    final within = group.contains(selected);
    // Horizon's chevron points along the row while closed and down once
    // open; the others point down and turn over.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final chevron = AnimatedRotation(
      turns:
          theme.horizon ? (open ? 0 : (rtl ? 0.25 : -0.25)) : (open ? 0.5 : 0),
      duration: theme.groupAnimationDuration,
      curve: theme.groupAnimationCurve,
      child: Icon(
        theme.groupTrailingIcon,
        color: theme.mutedColor,
        size: theme.horizon ? theme.iconSize : null,
      ),
    );
    // The region spans header *and* children, so moving the pointer down into
    // the children does not read as leaving the group.
    return MouseRegion(
      onEnter: (_) => _onGroupHover(true, group, theme),
      onExit: (_) => _onGroupHover(false, group, theme),
      child: Column(
        children: [
          _tile(
            item: group,
            theme: theme,
            v: v,
            depth: ancestors.length,
            selected: self,
            // Only a top-level group has a rail button whose pill to hand on.
            railSelected: ancestors.isEmpty && within,
            flyoutMarker: ancestors.isEmpty,
            iconSelected: self || within,
            semanticSelected: isLink ? self : null,
            // A group that navigates leaves its open state to its chevron.
            expanded: isLink ? null : open,
            onTap: isLink
                ? () => _open(group)
                : () => _toggleGroup(group, ancestors),
            trailing: isLink
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Horizon sets a navigating group's chevron apart.
                      if (theme.horizon)
                        Container(
                          width: 1,
                          height: theme.iconSize,
                          margin: const EdgeInsetsDirectional.only(start: 8),
                          color: theme.labelColor,
                        ),
                      Semantics(
                        expanded: open,
                        child: IconButton(
                          tooltip: open
                              ? widget.labels.collapseTooltip
                              : widget.labels.expandTooltip,
                          onPressed: () => _toggleGroup(group, ancestors),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints.tightFor(
                            width: 32,
                            height: 24,
                          ),
                          style: const ButtonStyle(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: chevron,
                        ),
                      ),
                    ],
                  )
                : chevron,
          ),
          _groupReveal(
            group,
            open,
            selected,
            theme,
            v: v,
            ancestors: [...ancestors, group.id],
          ),
        ],
      ),
    );
  }

  /// The children of an inline group, revealed or hidden — and, while the
  /// panel turns into the rail, folding away with it.
  Widget _groupReveal(
    DrawerGroup group,
    bool open,
    String? selected,
    ResolvedDrawerRailTheme theme, {
    required double v,
    required List<String> ancestors,
  }) {
    // At their full shape whatever the expansion: they have no rail buttons
    // to turn into, and fold away as a whole below.
    final children = Column(
      children: [
        for (final child in group.children)
          switch (child) {
            DrawerLink() => _linkTile(
                child,
                selected == child.id,
                theme,
                v: 1,
                depth: ancestors.length,
              ),
            DrawerGroup() =>
              _groupTile(child, selected, theme, v: 1, ancestors: ancestors),
          },
      ],
    );
    // With no time to animate in — reduced motion, or a zero duration set on
    // purpose — the children are simply there or not. AnimatedCrossFade's
    // AnimatedSize cannot run at a zero duration: it mutates itself inside its
    // own layout and trips a framework assertion the moment a group opens.
    final Widget reveal;
    if (theme.groupAnimationDuration == Duration.zero) {
      reveal = open ? children : const SizedBox(width: double.infinity);
    } else {
      reveal = AnimatedCrossFade(
        firstChild: const SizedBox(width: double.infinity),
        secondChild: children,
        crossFadeState:
            open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        duration: theme.groupAnimationDuration,
        // Without these the reveal defaults to a linear height tween, which
        // reads as mechanical next to the eased width animation.
        sizeCurve: theme.groupAnimationCurve,
        firstCurve: theme.groupAnimationCurve,
        secondCurve: theme.groupAnimationCurve,
      );
    }
    return ClipRect(
      clipBehavior: v < 1 ? Clip.hardEdge : Clip.none,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: v,
        child: Opacity(opacity: _labelFade(v), child: reveal),
      ),
    );
  }

  /// Toggles a group from an explicit click, which also *pins* it: a group the
  /// user clicked open must not close just because the pointer left.
  ///
  /// A click on a group hover already opened pins it as it is. Hover opens
  /// after [DrawerRailTheme.hoverOpenDelay] — quicker than anyone clicks — so
  /// toggling there shut nearly every group the user was reaching to open.
  void _toggleGroup(DrawerGroup group, List<String> ancestors) {
    _groupTimers.remove(group.id)?.cancel();
    // A hover-opened group still open is pinned as it is; one something else
    // closed since (an accordion, the app) opens like any other.
    if (_hoverOpenedGroupIds.remove(group.id) &&
        _controller.isGroupExpanded(group.id)) {
      return;
    }
    _controller.toggleGroup(group.id, ancestors: ancestors);
  }

  // ---- Rail (collapsed) tiles ---------------------------------------------

  Widget _railLink(
    DrawerLink link,
    bool isSelected,
    ResolvedDrawerRailTheme theme,
  ) {
    return MouseRegion(
      onEnter: (_) => _onLinkHover(true, link, theme),
      onExit: (_) => _onLinkHover(false, link, theme),
      child: _RailButton(
        icon: isSelected ? link.selectedIcon ?? link.icon : link.icon,
        initial: link.label,
        tooltip: link.label,
        selected: isSelected,
        danger: link.danger,
        emphasized: link.emphasized,
        badge: link.badge,
        theme: theme,
        onTap: link.enabled ? () => _open(link) : null,
      ),
    );
  }

  Widget _railGroup(
    DrawerGroup group,
    String? selected,
    ResolvedDrawerRailTheme theme,
  ) {
    final active = selected == group.id || group.contains(selected);
    return _railFlyout(
      id: group.id,
      icon: active ? group.selectedIcon ?? group.icon : group.icon,
      label: group.label,
      selected: active,
      badge: group.badge,
      // A group that navigates has its header to show, children or not.
      hasItems: group.children.isNotEmpty || group.onTap != null,
      items: () => _groupFlyoutItems(group, selected, theme),
      theme: theme,
      marker: true,
    );
  }

  /// A rail button that opens [items] as a flyout beside the rail: a group's
  /// children, or the entries the rail has no room for.
  Widget _railFlyout({
    required String id,
    required IconData? icon,
    required String label,
    required bool selected,
    required bool hasItems,
    required List<Widget> Function() items,
    required ResolvedDrawerRailTheme theme,
    DrawerBadge? badge,
    bool marker = false,
  }) {
    // Owned by the state (not the builder callback) so the flyout can be kept
    // open from the menu panel as well as from the rail button.
    final menu = _menuControllers.putIfAbsent(id, MenuController.new);
    final onRight = theme.position == DrawerRailPosition.right;
    // Captured outside the flyout, so the RTL wrapper below cannot leak into
    // the items themselves.
    final appDirection = Directionality.of(context);
    // The anchor ends where the button's slot ends, which is still inside the
    // rail: the content padding sits between it and the rail's edge facing
    // the content, which is the edge the flyout has to clear.
    // Measured from the anchor alone, the flyout overlapped the rail by that
    // padding minus the gap — on a rail and flyout of the same color, it read
    // as glued to the rail rather than opening beside it.
    final padding = theme.contentPadding.resolve(appDirection);
    final innerInset = onRight ? padding.left : padding.right;
    final anchored = MenuAnchor(
      controller: menu,
      // The flyout also closes on its own — a tap outside, Escape, an item
      // chosen — and must not be remembered as hover-opened after that.
      onClose: () => _hoverOpenedMenuIds.remove(id),
      // Open beside the rail, not below the button: the default placement drops
      // the flyout straight over the next rail buttons, so the group underneath
      // an open group could not be reached at all — fatal with hover, where the
      // pointer has to travel *through* the overlay to get anywhere.
      alignmentOffset: Offset(innerInset + _flyoutGap, 0),
      style: _flyoutStyle(theme),
      // Entering an item cancels the pending close, so the flyout survives
      // the pointer travelling from the rail button across to the overlay.
      menuChildren: [
        for (final child in _flyoutChildren(theme, items()))
          MouseRegion(
            onEnter: (_) =>
                _onMenuHover(true, id, menu, theme, hasItems: hasItems),
            onExit: (_) =>
                _onMenuHover(false, id, menu, theme, hasItems: hasItems),
            child: Directionality(textDirection: appDirection, child: child),
          ),
      ],
      builder: (context, controller, _) => MouseRegion(
        onEnter: (_) =>
            _onMenuHover(true, id, controller, theme, hasItems: hasItems),
        onExit: (_) =>
            _onMenuHover(false, id, controller, theme, hasItems: hasItems),
        // Back to the app's direction, like the items below: the badge dot
        // follows it, and must sit where it does on the rail's links.
        child: Directionality(
          textDirection: appDirection,
          child: _RailButton(
            icon: icon,
            initial: label,
            tooltip: label,
            selected: selected,
            expanded: controller.isOpen,
            flyout: marker,
            theme: theme,
            badge: badge,
            onTap: () {
              _menuTimers.remove(id)?.cancel();
              // A peek still counting down would swap the rail, and the
              // flyout this click opens, for the panel.
              _peekTimer?.cancel();
              // Removed either way: a flyout torn down with the rail never
              // runs onClose, and a stale mark swallowed the click closing it.
              final hoverOpened = _hoverOpenedMenuIds.remove(id);
              if (!controller.isOpen) {
                _openMenu(id, controller, hasItems: hasItems);
              } else if (!hoverOpened) {
                controller.close();
              }
              // Otherwise hover opened it and the click pins it, exactly as
              // _toggleGroup does for an inline group.
            },
          ),
        ),
      ),
    );

    // A flyout on a right-hand rail has to grow *leftwards*, and the only lever
    // MenuAnchor gives for that is directionality: in RTL it measures from the
    // anchor's start edge instead of its end. Each item flips back to the app's
    // own direction so the icons and text still read normally.
    if (!onRight) return anchored;
    return Directionality(textDirection: TextDirection.rtl, child: anchored);
  }

  /// The style of a flyout's menu. In a fluid design the flyout draws its own
  /// surface, in [_FlyoutReveal], so it can ease in, and the menu's is left
  /// bare.
  MenuStyle _flyoutStyle(ResolvedDrawerRailTheme theme) {
    if (theme.fluid) {
      return const MenuStyle(
        alignment: AlignmentDirectional.topEnd,
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        shadowColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
      );
    }
    return MenuStyle(
      alignment: AlignmentDirectional.topEnd,
      backgroundColor: WidgetStatePropertyAll(theme.menuBackgroundColor),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.itemBorderRadius),
        ),
      ),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 4)),
    );
  }

  /// A flyout's [items] as its menu children: as they are in v1, inside one
  /// surface that eases in otherwise.
  List<Widget> _flyoutChildren(
    ResolvedDrawerRailTheme theme,
    List<Widget> items,
  ) {
    if (!theme.fluid) return items;
    return [_FlyoutReveal(theme: theme, children: items)];
  }

  /// The rail's entries, with those it has no room for moved into a "more"
  /// button at the bottom — see [DrawerRailOverflow.menu].
  Widget _railWithOverflow(String? selected, ResolvedDrawerRailTheme theme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding =
            theme.contentPadding.resolve(Directionality.of(context));
        // A rail button with its margins, and a section's divider with its.
        final slot = theme.railItemHeight + 2 * theme.railGap;
        double height(DrawerEntry e) => e is DrawerSection ? 9 : slot;
        final entries = widget.entries;
        final room = constraints.maxHeight - padding.vertical;
        var shown = entries.length;
        if (entries.fold<double>(0, (sum, e) => sum + height(e)) > room) {
          var used = slot;
          shown = 0;
          while (
              shown < entries.length && used + height(entries[shown]) <= room) {
            used += height(entries[shown]);
            shown++;
          }
          // Never end on a divider with nothing under it.
          while (shown > 0 && entries[shown - 1] is DrawerSection) {
            shown--;
          }
        }
        final rest = entries.sublist(shown);
        return ListView(
          padding: theme.contentPadding,
          children: [
            for (final e in entries.take(shown))
              _entry(e, true, 0, selected, theme),
            if (rest.isNotEmpty)
              _railFlyout(
                id: _overflowId,
                icon: theme.overflowIcon,
                label: widget.labels.moreTooltip,
                selected: rest.any(
                  (e) =>
                      e is DrawerItem &&
                      (e.id == selected ||
                          (e is DrawerGroup && e.contains(selected))),
                ),
                hasItems: true,
                items: () => _menuEntries(rest, selected, theme),
                theme: theme,
              ),
          ],
        );
      },
    );
  }

  /// [entries] as flyout items: links as items, groups as submenus, sections
  /// as captions.
  List<Widget> _menuEntries(
    List<DrawerEntry> entries,
    String? selected,
    ResolvedDrawerRailTheme theme,
  ) {
    return [
      for (final e in entries)
        switch (e) {
          DrawerSection(:final label) => _flyoutCaption(
              theme.sectionUppercase ? label.toUpperCase() : label,
              theme.sectionTextStyle,
            ),
          DrawerLink() => _flyoutItem(e, selected == e.id, theme),
          DrawerGroup() => _flyoutSubmenu(e, selected, theme),
        },
    ];
  }

  /// What a group's flyout lists: its header, when it has one, then its
  /// children, with nested groups as submenus.
  List<Widget> _groupFlyoutItems(
    DrawerGroup group,
    String? selected,
    ResolvedDrawerRailTheme theme,
  ) {
    return [
      if (group.onTap != null || theme.flyoutHeader)
        _flyoutHeader(group, selected == group.id, theme),
      for (final child in group.children)
        switch (child) {
          DrawerLink() => _flyoutItem(child, selected == child.id, theme),
          DrawerGroup() => _flyoutSubmenu(child, selected, theme),
        },
    ];
  }

  Widget _flyoutCaption(String text, TextStyle style) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Text(text, style: style),
    );
  }

  /// The group's own label, in bold, atop its flyout: a link when the group
  /// navigates, a caption otherwise.
  Widget _flyoutHeader(
    DrawerGroup group,
    bool isSelected,
    ResolvedDrawerRailTheme theme,
  ) {
    final style =
        (isSelected ? theme.selectedLabelTextStyle : theme.labelTextStyle)
            .copyWith(fontWeight: FontWeight.w800);
    if (group.onTap == null) {
      return _flyoutCaption(
        group.label,
        style.copyWith(color: theme.labelColor),
      );
    }
    final fg = isSelected ? theme.onSelectedColor : theme.labelColor;
    return MenuItemButton(
      style: ButtonStyle(
        mouseCursor: WidgetStatePropertyAll(theme.clickableCursor),
        backgroundColor:
            isSelected ? WidgetStatePropertyAll(theme.selectedColor) : null,
        foregroundColor: WidgetStatePropertyAll(fg),
      ),
      onPressed: () => _open(group),
      child: Semantics(
        selected: isSelected,
        child: Text(group.label, style: style.copyWith(color: fg)),
      ),
    );
  }

  /// A group nested in a flyout, opening as a submenu of it.
  Widget _flyoutSubmenu(
    DrawerGroup group,
    String? selected,
    ResolvedDrawerRailTheme theme,
  ) {
    final active = selected == group.id || group.contains(selected);
    final icon = active ? group.selectedIcon ?? group.icon : group.icon;
    return SubmenuButton(
      style: ButtonStyle(
        mouseCursor: WidgetStatePropertyAll(theme.clickableCursor),
        foregroundColor: WidgetStatePropertyAll(theme.labelColor),
        iconColor: WidgetStatePropertyAll(theme.iconColor),
      ),
      menuStyle: _flyoutStyle(theme),
      leadingIcon: icon == null
          ? null
          : Icon(icon, size: theme.iconSize, color: theme.iconColor),
      menuChildren: [
        for (final child in _flyoutChildren(
          theme,
          _groupFlyoutItems(group, selected, theme),
        ))
          // A submenu draws in an overlay of its own: moving into it read as
          // leaving the rail's flyout, which closed under the pointer.
          MouseRegion(
            onEnter: (_) => _onSubmenuHover(true, theme),
            onExit: (_) => _onSubmenuHover(false, theme),
            child: child,
          ),
      ],
      child: Text(
        group.label,
        style: (active ? theme.selectedLabelTextStyle : theme.labelTextStyle)
            .copyWith(color: theme.labelColor),
      ),
    );
  }

  /// A link inside a rail group's flyout, styled like its counterpart in the
  /// panel. Flyout items used to be plain menu entries in the ambient text
  /// color: no selected pill, no danger tint, no badge, and labelColor
  /// ignored.
  Widget _flyoutItem(
    DrawerLink link,
    bool isSelected,
    ResolvedDrawerRailTheme theme,
  ) {
    Color iconFg;
    Color fg;
    if (isSelected) {
      iconFg = fg = theme.onSelectedColor;
    } else if (link.danger) {
      iconFg = fg = theme.errorColor;
    } else if (link.emphasized) {
      iconFg = fg = theme.indicatorColor;
    } else {
      iconFg = theme.iconColor;
      fg = theme.labelColor;
    }
    // The explicit colors below override Material's disabled ones, so they
    // carry the disabled look themselves, as in the panel.
    if (!link.enabled) {
      iconFg = iconFg.withValues(alpha: 0.38);
      fg = fg.withValues(alpha: 0.38);
    }
    final style =
        isSelected ? theme.selectedLabelTextStyle : theme.labelTextStyle;
    final icon = isSelected ? link.selectedIcon ?? link.icon : link.icon;
    return MenuItemButton(
      style: ButtonStyle(
        mouseCursor: WidgetStatePropertyAll(
          link.enabled ? theme.clickableCursor : theme.inertCursor,
        ),
        backgroundColor:
            isSelected ? WidgetStatePropertyAll(theme.selectedColor) : null,
        foregroundColor: WidgetStatePropertyAll(fg),
        iconColor: WidgetStatePropertyAll(iconFg),
      ),
      leadingIcon:
          icon == null ? null : Icon(icon, size: theme.iconSize, color: iconFg),
      trailingIcon: link.badge?.label == null
          ? null
          : _badge(link.badge!, isSelected, theme),
      onPressed: link.enabled ? () => _open(link) : null,
      child: Semantics(
        selected: isSelected,
        child: Text(link.label, style: style.copyWith(color: fg)),
      ),
    );
  }

  // ---- Shared bits ---------------------------------------------------------

  Widget _badge(DrawerBadge badge, bool onPill, ResolvedDrawerRailTheme theme) {
    final label = badge.label;
    if (label == null) return const SizedBox.shrink();
    final Color bg;
    final Color fg;
    if (badge.isCount) {
      bg = theme.badgeCountColor;
      fg = theme.onBadgeCountColor;
    } else {
      bg = onPill ? theme.onSelectedColor : theme.badgeTextColor;
      fg = onPill ? theme.selectedColor : theme.onBadgeTextColor;
    }
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      // A new count pops in rather than flicking over.
      child: !theme.fluid
          ? Text(label, style: theme.badgeTextStyle.copyWith(color: fg))
          : AnimatedSwitcher(
              duration: theme.hoverAnimationDuration,
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: Tween<double>(begin: 0.6, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Text(
                label,
                key: ValueKey(label),
                style: theme.badgeTextStyle.copyWith(color: fg),
              ),
            ),
    );
  }

  /// Opens [item] — a link, or a group that navigates — from whichever way
  /// in: a tap, a hover dwell, the search.
  void _open(DrawerItem item) {
    final onTap = switch (item) {
      DrawerLink(:final enabled, :final onTap) => enabled ? onTap : null,
      DrawerGroup(:final onTap) => onTap,
    };
    if (onTap == null) return;
    // A click beats a hover dwell still counting down on some other item.
    _linkTimer?.cancel();
    // A result chosen from a search the rail button opened ends that search.
    _endSearchPeek();
    if (widget.selectOnTap) _controller.select(item.id);
    onTap(context);
  }
}

/// The mode the mode menu checks: the controller's, or until one is set, the
/// one the drawer is in — with [hoverByDefault], whether the theme opens the
/// rail on hover.
DrawerRailMode _menuMode(
  DrawerRailController controller, {
  required bool hoverByDefault,
}) {
  final mode = controller.mode;
  if (mode != null) return mode;
  if (!controller.collapsed) return DrawerRailMode.expanded;
  return hoverByDefault
      ? DrawerRailMode.expandOnHover
      : DrawerRailMode.collapsed;
}

/// The breathing room left between the rail and a flyout opened beside it.
const double _flyoutGap = 4;

/// The size of the arrow Horizon puts beside a group's icon in the rail.
const double _markerSize = 12;

/// The arrow beside a group's icon in Horizon's rail, saying it opens a
/// flyout.
Widget _flyoutMarker(Color color) =>
    Icon(Icons.chevron_right_rounded, size: _markerSize, color: color);

/// The bar on the leading edge of Horizon's selected item. The item's rounded
/// clip rounds its ends.
Widget _selectionBar(ResolvedDrawerRailTheme theme) =>
    Container(width: 3, color: theme.indicatorColor);

/// The outline of an emphasized link.
Border _actionBorder(ResolvedDrawerRailTheme theme) =>
    Border.all(color: theme.dividerColor ?? const Color(0xFFBCC3CA));

/// The id the rail's "more" flyout keeps its menu controller and timers
/// under. No entry can collide with it: ids are the app's strings, and this
/// one starts with a NUL.
const String _overflowId = '\u0000overflow';

/// The dot a rail button shows for a [badge], or `null` without one.
Widget? _dot(DrawerBadge? badge, bool selected, ResolvedDrawerRailTheme theme) {
  if (badge?.label == null) return null;
  return Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      // On the selected pill, which is selectedColor too, a text badge's dot
      // used to vanish.
      color: badge!.isCount
          ? theme.badgeCountColor
          : selected
              ? theme.onSelectedColor
              // Horizon's selected tint is too pale for a dot on white.
              : (theme.horizon ? theme.indicatorColor : theme.selectedColor),
      shape: BoxShape.circle,
      border: Border.all(color: theme.backgroundColor, width: 1.5),
    ),
  );
}

/// The first letter of [label], standing in for the icon of a text-only item
/// in the rail.
Widget _initial(String label, Color color, ResolvedDrawerRailTheme theme) {
  final text = label.trim();
  return Center(
    child: Text(
      text.isEmpty ? '' : text.characters.first.toUpperCase(),
      style: theme.labelTextStyle.copyWith(
        color: color,
        fontSize: theme.railIconSize * 0.8,
        fontWeight: FontWeight.w800,
        height: 1,
      ),
    ),
  );
}

/// A single icon button in the collapsed rail: tooltip, selected pill and an
/// optional badge dot.
class _RailButton extends StatefulWidget {
  const _RailButton({
    required this.icon,
    required this.initial,
    required this.tooltip,
    required this.selected,
    required this.theme,
    required this.onTap,
    this.danger = false,
    this.emphasized = false,
    this.flyout = false,
    this.badge,
    this.expanded,
  });

  /// The icon, or `null` to show the first letter of [initial] instead.
  final IconData? icon;
  final String initial;
  final String tooltip;
  final bool selected;
  final ResolvedDrawerRailTheme theme;

  /// `null` for a disabled link, which is then drawn muted.
  final VoidCallback? onTap;
  final bool danger;
  final bool emphasized;

  /// Whether the button opens a group's flyout, which Horizon marks with an
  /// arrow beside the icon.
  final bool flyout;
  final DrawerBadge? badge;

  /// Whether a group's flyout is open; `null` for a link.
  final bool? expanded;

  @override
  State<_RailButton> createState() => _RailButtonState();
}

class _RailButtonState extends State<_RailButton> {
  final _tooltip = GlobalKey<TooltipState>();
  bool _tooltipFromFocus = false;

  /// A rail button is an icon and nothing else, so its tooltip *is* its label.
  /// A pointer gets it on hover; keyboard focus used to get nothing, leaving
  /// someone tabbing down the rail to guess what each icon does.
  void _onFocusChange(bool focused) {
    if (!focused) {
      // A tooltip shown with ensureTooltipVisible stays up until dismissed,
      // and Tooltip offers no way to dismiss just one. So this is global —
      // but it only runs when focus leaves a button whose tooltip focus
      // itself put up.
      if (_tooltipFromFocus) Tooltip.dismissAllToolTips();
      _tooltipFromFocus = false;
      return;
    }
    if (FocusManager.instance.highlightMode != FocusHighlightMode.traditional) {
      return;
    }
    // After the focus change has settled: the button losing focus dismisses
    // tooltips in the same pass, and must not take this one with it.
    scheduleMicrotask(() {
      if (!mounted) return;
      _tooltipFromFocus =
          _tooltip.currentState?.ensureTooltipVisible() ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    var fg = widget.selected
        ? theme.onSelectedColor
        : widget.danger
            ? theme.errorColor
            : widget.emphasized
                ? theme.indicatorColor
                : theme.iconColor;
    if (widget.onTap == null) fg = fg.withValues(alpha: 0.38);
    final dot = _dot(widget.badge, widget.selected, theme);
    final icon = widget.icon;
    final Widget glyph = icon != null
        ? Icon(icon, size: theme.railIconSize, color: fg)
        : SizedBox.square(
            dimension: theme.railIconSize,
            child: _initial(widget.initial, fg, theme),
          );
    // Around the Tooltip, so its message becomes this node's label; and the
    // padding, which the rail's tap-target size has always been measured with.
    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      expanded: widget.expanded,
      enabled: widget.onTap != null,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: theme.railGap,
          horizontal: theme.railInset,
        ),
        // Not while its flyout is open: the flyout says what the button is, and
        // the tooltip only got in its way.
        child: TooltipVisibility(
          visible: widget.expanded != true,
          child: Tooltip(
            key: _tooltip,
            message: widget.tooltip,
            // Reports focus landing on the button inside without being a focus
            // stop of its own.
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: _onFocusChange,
              child: AnimatedPressCard(
                onTap: widget.onTap,
                pressedScale: theme.pressedScale,
                pressAnimationDuration: theme.pressAnimationDuration,
                hoverEffect: theme.hoverEffect,
                hoverShadowColor: theme.hoverShadowColor,
                hoverHighlightColor: theme.hoverHighlightColor,
                hoverAnimationDuration: theme.hoverAnimationDuration,
                hoverAnimationCurve: theme.hoverAnimationCurve,
                clickableCursor: theme.clickableCursor,
                inertCursor: theme.inertCursor,
                focusColor: theme.focusColor,
                surfaceColor: theme.backgroundColor,
                baseColor:
                    widget.selected ? theme.selectedColor : Colors.transparent,
                borderRadius:
                    BorderRadius.all(Radius.circular(theme.itemBorderRadius)),
                child: Container(
                  height: theme.railItemHeight,
                  decoration: widget.emphasized
                      ? BoxDecoration(
                          border: _actionBorder(theme),
                          borderRadius:
                              BorderRadius.circular(theme.itemBorderRadius),
                        )
                      : null,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (widget.flyout && theme.horizon)
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            glyph,
                            PositionedDirectional(
                              start: theme.railIconSize,
                              top: (theme.railIconSize - _markerSize) / 2,
                              child: _flyoutMarker(fg),
                            ),
                          ],
                        )
                      else
                        glyph,
                      if (dot != null)
                        PositionedDirectional(top: 8, end: 14, child: dot),
                      if (widget.selected && theme.horizon)
                        PositionedDirectional(
                          start: 0,
                          top: 0,
                          bottom: 0,
                          child: _selectionBar(theme),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The collapse button's variants that come with the mode menu — see
/// [DrawerCollapseButton.menu], [DrawerCollapseButton.toggleWithContextMenu]
/// and [DrawerCollapseButton.toggleWithArrow].
class _ModeButton extends StatefulWidget {
  const _ModeButton({
    required this.style,
    required this.toggle,
    required this.mode,
    required this.theme,
    required this.labels,
    required this.color,
    required this.onSelect,
    required this.onMenuOpenChanged,
  });

  final DrawerCollapseButton style;

  /// The plain collapse/expand button the toggle variants build on, given
  /// what a long press on it does: the button's own long press, since its
  /// tooltip would win one claimed around it.
  final Widget Function({VoidCallback? onLongPress}) toggle;

  /// The mode to check in the menu.
  final DrawerRailMode mode;
  final ResolvedDrawerRailTheme theme;
  final DrawerRailLabels labels;

  /// The color of the mode button and of the arrow.
  final Color color;
  final ValueChanged<DrawerRailMode> onSelect;
  final ValueChanged<bool> onMenuOpenChanged;

  @override
  State<_ModeButton> createState() => _ModeButtonState();
}

class _ModeButtonState extends State<_ModeButton> {
  final _menu = MenuController();
  final _arrowFocus = FocusNode();
  bool _hovered = false;
  bool _focused = false;

  /// Whether this button turned the browser's context menu off.
  bool _browserMenuOff = false;

  @override
  void initState() {
    super.initState();
    _arrowFocus.addListener(_rebuild);
  }

  @override
  void dispose() {
    // An unmounted region never sees the pointer leave.
    _hovered = _focused = false;
    _syncBrowserMenu();
    _arrowFocus.dispose();
    super.dispose();
  }

  void _hover(bool hovered) {
    if (!mounted) return;
    setState(() => _hovered = hovered);
    _syncBrowserMenu();
  }

  /// On the web the browser answers a right-click, Shift+F10 and the
  /// context-menu key with its own menu, opened over the mode menu, so it is
  /// off while the pointer is over the button or the button has focus.
  void _syncBrowserMenu() {
    final off =
        (_hovered || _focused) && widget.style != DrawerCollapseButton.menu;
    if (!kIsWeb || off == _browserMenuOff) return;
    // An app that turned it off itself keeps it off.
    // shortcut: `enabled` lags its async setter by a frame, so two such
    // buttons edge to edge could misread it; count owners if that ever ships.
    if (off && !BrowserContextMenu.enabled) return;
    _browserMenuOff = off;
    unawaited(
      off
          ? BrowserContextMenu.disableContextMenu()
          : BrowserContextMenu.enableContextMenu(),
    );
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _toggleMenu() {
    if (_menu.isOpen) {
      _menu.close();
    } else {
      // The button's tooltip would sit on top of the menu opening under it.
      Tooltip.dismissAllToolTips();
      _menu.open();
    }
  }

  String _label(DrawerRailMode mode) => switch (mode) {
        DrawerRailMode.expanded => widget.labels.modeExpanded,
        DrawerRailMode.collapsed => widget.labels.modeCollapsed,
        DrawerRailMode.expandOnHover => widget.labels.modeExpandOnHover,
      };

  /// The toggle, which also opens the menu on a right-click, a long press, or
  /// Shift+F10 or the context-menu key; screen readers get it as an action.
  Widget _toggleWithContextMenu() {
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: widget.labels.modeTooltip): _toggleMenu,
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.f10, shift: true):
              _toggleMenu,
          const SingleActivator(LogicalKeyboardKey.contextMenu): _toggleMenu,
        },
        child: GestureDetector(
          onSecondaryTap: _toggleMenu,
          child: widget.toggle(onLongPress: _toggleMenu),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return MenuAnchor(
      controller: _menu,
      onOpen: () => widget.onMenuOpenChanged(true),
      onClose: () => widget.onMenuOpenChanged(false),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(theme.menuBackgroundColor),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(theme.itemBorderRadius),
          ),
        ),
        padding:
            const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 4)),
      ),
      menuChildren: [
        for (final mode in DrawerRailMode.values)
          MenuItemButton(
            style: ButtonStyle(
              mouseCursor: WidgetStatePropertyAll(theme.clickableCursor),
              foregroundColor: WidgetStatePropertyAll(theme.labelColor),
              iconColor: WidgetStatePropertyAll(theme.labelColor),
            ),
            leadingIcon: Icon(
              Icons.check_rounded,
              size: theme.iconSize,
              color:
                  mode == widget.mode ? theme.labelColor : Colors.transparent,
            ),
            onPressed: () => widget.onSelect(mode),
            child: Semantics(
              checked: mode == widget.mode,
              inMutuallyExclusiveGroup: true,
              child: Text(
                _label(mode),
                style: theme.labelTextStyle.copyWith(color: theme.labelColor),
              ),
            ),
          ),
      ],
      builder: (context, controller, _) {
        final arrowShown =
            _hovered || _arrowFocus.hasFocus || controller.isOpen;
        final button = TooltipVisibility(
          visible: !controller.isOpen,
          child: switch (widget.style) {
            DrawerCollapseButton.menu => IconButton(
                tooltip: widget.labels.modeTooltip,
                color: widget.color,
                icon: Icon(theme.modeIcon),
                onPressed: _toggleMenu,
              ),
            DrawerCollapseButton.toggleWithArrow => Stack(
                children: [
                  _toggleWithContextMenu(),
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    // Hidden, it must not take taps either: a touch screen
                    // never hovers, so the toggle's corner opened the menu.
                    child: IgnorePointer(
                      ignoring: !arrowShown,
                      child: AnimatedOpacity(
                        opacity: arrowShown ? 1 : 0,
                        duration: theme.hoverAnimationDuration,
                        child: IconButton(
                          focusNode: _arrowFocus,
                          tooltip: widget.labels.modeTooltip,
                          color: widget.color,
                          iconSize: 16,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          // 16 px once compact density takes its 8 off: a
                          // 24 px target here would cover the chevron's
                          // centre and take its clicks.
                          constraints: const BoxConstraints.tightFor(
                            width: 24,
                            height: 24,
                          ),
                          style: const ButtonStyle(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Icon(theme.groupTrailingIcon),
                          onPressed: _toggleMenu,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            _ => _toggleWithContextMenu(),
          },
        );
        return MouseRegion(
          onEnter: (_) => _hover(true),
          onExit: (_) => _hover(false),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) {
              _focused = focused;
              _syncBrowserMenu();
            },
            child: button,
          ),
        );
      },
    );
  }
}

/// A flyout's surface and items, which ease in — fading, and sliding out
/// from the rail — each time the flyout opens, rather than popping up.
class _FlyoutReveal extends StatelessWidget {
  const _FlyoutReveal({required this.theme, required this.children});

  final ResolvedDrawerRailTheme theme;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final surface = Material(
      color: theme.menuBackgroundColor,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.itemBorderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
    final duration = theme.groupAnimationDuration;
    if (duration == Duration.zero) return surface;
    final slide = theme.position == DrawerRailPosition.right ? 8.0 : -8.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: theme.groupAnimationCurve,
      child: surface,
      builder: (context, t, child) => Opacity(
        // An overshooting groupAnimationCurve (easeOutBack) runs t past 1.
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(slide * (1 - t), 0),
          child: child,
        ),
      ),
    );
  }
}

enum _Slot { head, menu, foot }

/// Stacks the drawer's parts: the head at its own height, the foot at its own
/// height up to what the head leaves, and the menu in the rest. A head taller
/// than the window runs past its end, where the drawer clips it.
class _DrawerLayout extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final width = BoxConstraints.tightFor(width: size.width);
    final head = layoutChild(_Slot.head, width).height;
    final room = math.max(0.0, size.height - head);
    final foot =
        layoutChild(_Slot.foot, width.copyWith(maxHeight: room)).height;
    layoutChild(
      _Slot.menu,
      BoxConstraints.tight(Size(size.width, room - foot)),
    );
    positionChild(_Slot.head, Offset.zero);
    positionChild(_Slot.menu, Offset(0, head));
    positionChild(_Slot.foot, Offset(0, head + room - foot));
  }

  @override
  bool shouldRelayout(_DrawerLayout oldDelegate) => false;
}

/// Lays [child] out [width] wide whatever room it is given, clipping what
/// does not fit, so an item's label and badge keep their places while the
/// item narrows into a rail button, instead of being squeezed into an
/// ellipsis on the way.
class _Unsqueezed extends StatelessWidget {
  const _Unsqueezed({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: OverflowBox(
        alignment: AlignmentDirectional.centerStart,
        minWidth: math.max(0, width),
        maxWidth: math.max(0, width),
        fit: OverflowBoxFit.deferToChild,
        child: child,
      ),
    );
  }
}

/// Lays out [rail] and [panel] over one another and takes a height between
/// theirs — [rail]'s at [t] 0, [panel]'s at 1 — so a part of the drawer that
/// changes shape between the rail and the panel grows or shrinks rather than
/// jumping. Each child is centred in that height and clipped to it, and only
/// [panel] takes pointer events.
class _Morph extends MultiChildRenderObjectWidget {
  _Morph({required this.t, required Widget rail, required Widget panel})
      : super(
          children: [
            KeyedSubtree(key: const ValueKey('rail'), child: rail),
            KeyedSubtree(key: const ValueKey('panel'), child: panel),
          ],
        );

  final double t;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMorph(t);

  @override
  void updateRenderObject(BuildContext context, _RenderMorph renderObject) {
    renderObject.t = t;
  }
}

class _MorphParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderMorph extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MorphParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MorphParentData> {
  _RenderMorph(this._t);

  double _t;
  set t(double value) {
    if (value == _t) return;
    _t = value;
    markNeedsLayout();
  }

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MorphParentData) {
      child.parentData = _MorphParentData();
    }
  }

  BoxConstraints _inner(BoxConstraints constraints) => BoxConstraints(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
      );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final rail = firstChild!.getDryLayout(_inner(constraints));
    final panel = lastChild!.getDryLayout(_inner(constraints));
    return constraints.constrain(
      Size(
        math.max(rail.width, panel.width),
        lerpDouble(rail.height, panel.height, _t)!,
      ),
    );
  }

  @override
  void performLayout() {
    final rail = firstChild!;
    final panel = lastChild!;
    rail.layout(_inner(constraints), parentUsesSize: true);
    panel.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(
      Size(
        math.max(rail.size.width, panel.size.width),
        lerpDouble(rail.size.height, panel.size.height, _t)!,
      ),
    );
    for (final child in [rail, panel]) {
      (child.parentData! as _MorphParentData).offset =
          Offset(0, (size.height - child.size.height) / 2);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final overflows = firstChild!.size.height > size.height ||
        lastChild!.size.height > size.height;
    if (!overflows) {
      _clip.layer = null;
      defaultPaint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      defaultPaint,
      oldLayer: _clip.layer,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final panel = lastChild!;
    final offset = (panel.parentData! as _MorphParentData).offset;
    return result.addWithPaintOffset(
      offset: offset,
      position: position,
      hitTest: (result, transformed) =>
          panel.hitTest(result, position: transformed),
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
