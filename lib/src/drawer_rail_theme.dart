import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Which side of the screen the drawer sits on.
///
/// Controls which edge is rounded and the direction of the default shadow.
enum DrawerRailPosition {
  /// The drawer sits on the left; its right edge is rounded.
  left,

  /// The drawer sits on the right; its left edge is rounded.
  right,
}

/// The visual feedback shown when an item is hovered.
enum DrawerHoverEffect {
  /// The item lifts with a soft shadow (an opaque surface is painted behind it
  /// so the shadow reads as elevation rather than a colored haze).
  shadow,

  /// The item's background is tinted with a subtle highlight. No shadow.
  highlight,

  /// No hover feedback. The press micro-scale still applies.
  none,
}

/// How an interaction is triggered on pointer-capable platforms (web,
/// desktop).
///
/// Hover is always *additive*: the tap/click path keeps working in every mode,
/// so touch users — where hover events never fire — are never locked out of an
/// item.
enum DrawerActivationMode {
  /// The interaction only happens on tap/click. This is the default, and the
  /// only mode that works on touch devices.
  click,

  /// The interaction also happens when the mouse pointer rests over the
  /// target. Tap/click keeps working.
  hover,
}

/// The drawer's design, by version. Each one is kept as it shipped, so an
/// app picks the one it wants and keeps it until it chooses to move on.
enum DrawerRailDesign {
  /// The drawer as it was up to 0.9: the panel and the rail swap at once
  /// when it collapses or expands, while its width slides. The default.
  v1,

  /// The v1 look, in fluid motion: the panel eases into the rail's shape —
  /// items narrowing into rail buttons, labels fading, captions thinning to
  /// dividers, the header and footer easing to their new height — so nothing
  /// jumps; flyouts slide out of the rail, the collapse chevron turns over,
  /// and a badge's new count pops in.
  v2,

  /// The SAP Fiori Horizon web side navigation, with v2's motion: flat, with
  /// a soft two-layer shadow, compact rows, a selected item
  /// marked by a tint and a bar on its leading edge, and an arrow beside
  /// each group in the rail. Start from [DrawerRailTheme.version] to get its
  /// sizes and colors as well.
  v3,
}

/// What the collapsed rail does with entries it has no room for.
enum DrawerRailOverflow {
  /// The rail scrolls, like the panel. The default.
  scroll,

  /// The entries that do not fit move into a "more" button at the bottom of
  /// the rail, which opens them as a flyout.
  menu,
}

/// Visual configuration for a [DrawerRail].
///
/// Every field is optional. Any value left `null` falls back to a sensible
/// default derived from the ambient [ThemeData] / [ColorScheme], so the drawer
/// blends into the surrounding app theme out of the box. Provide a
/// [DrawerRailTheme] only for the pieces you want to override — the whole
/// surface (sizes, paddings, colors, text styles, icons, animation) is exposed
/// so the drawer can be styled to taste.
///
/// Pass it to `DrawerRail.theme`, or register it once in
/// [ThemeData.extensions] so every drawer picks it up and light/dark theme
/// switches animate it along with the rest of the app.
@immutable
class DrawerRailTheme extends ThemeExtension<DrawerRailTheme> {
  /// Creates a drawer theme. All parameters are optional.
  const DrawerRailTheme({
    this.expandedWidth = 300,
    this.railWidth = 76,
    this.borderRadius = 24,
    this.itemBorderRadius = 14,
    this.position = DrawerRailPosition.left,
    this.animationDuration = const Duration(milliseconds: 240),
    this.animationCurve = Curves.easeOutCubic,
    this.groupAnimationDuration = const Duration(milliseconds: 200),
    this.groupAnimationCurve = Curves.easeOutCubic,
    this.hoverAnimationDuration = const Duration(milliseconds: 160),
    this.hoverAnimationCurve = Curves.easeOut,
    this.iconSize = 20,
    this.railIconSize = 22,
    this.railItemHeight = 44,
    this.pressedScale = 0.97,
    this.pressAnimationDuration = const Duration(milliseconds: 140),
    this.sectionUppercase = true,
    this.contentPadding =
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.groupChildIndent = 24,
    this.headerPadding = const EdgeInsets.fromLTRB(16, 12, 8, 8),
    this.railHeaderPadding = const EdgeInsets.symmetric(vertical: 12),
    this.searchPadding = const EdgeInsets.fromLTRB(16, 0, 16, 8),
    this.footerMaxHeight,
    this.backgroundColor,
    this.selectedColor,
    this.onSelectedColor,
    this.iconColor,
    this.labelColor,
    this.sectionColor,
    this.badgeTextColor,
    this.badgeCountColor,
    this.menuBackgroundColor,
    this.searchFillColor,
    this.mutedColor,
    this.dividerColor,
    this.focusColor,
    this.hoverEffect = DrawerHoverEffect.shadow,
    this.hoverShadowColor,
    this.hoverHighlightColor,
    this.railTrigger = DrawerActivationMode.click,
    this.groupTrigger = DrawerActivationMode.click,
    this.linkTrigger = DrawerActivationMode.click,
    this.railAutoCollapse = false,
    this.hoverOpenDelay = const Duration(milliseconds: 120),
    this.hoverCloseDelay = const Duration(milliseconds: 220),
    this.hoverSelectDelay = const Duration(milliseconds: 300),
    this.hoverAutoCollapseDelay = const Duration(milliseconds: 450),
    this.clickableCursor = SystemMouseCursors.click,
    this.inertCursor = SystemMouseCursors.basic,
    this.shadow,
    this.labelTextStyle,
    this.selectedLabelTextStyle,
    this.sectionTextStyle,
    this.badgeTextStyle,
    this.collapseIcon = Icons.chevron_left_rounded,
    this.expandIcon = Icons.chevron_right_rounded,
    this.searchIcon = Icons.search_rounded,
    this.clearSearchIcon = Icons.close_rounded,
    this.groupTrailingIcon = Icons.keyboard_arrow_down_rounded,
    this.modeIcon = Icons.view_sidebar_outlined,
    this.overflowIcon = Icons.more_horiz_rounded,
    this.wrapLabels = false,
    this.dynamicWidth = false,
    this.flyoutHeader = false,
    this.railOverflow = DrawerRailOverflow.scroll,
    this.design = DrawerRailDesign.v1,
    this.indicatorColor,
    this.iconSpacing = 16,
  });

  /// The width of the drawer when expanded. Defaults to `300`.
  final double expandedWidth;

  /// The width of the collapsed icon rail. Defaults to `76`.
  final double railWidth;

  /// The corner radius applied to the inner (rounded) edge of the drawer.
  final double borderRadius;

  /// The corner radius of individual items (links, groups, rail buttons).
  final double itemBorderRadius;

  /// Which side of the screen the drawer sits on. Defaults to
  /// [DrawerRailPosition.left].
  final DrawerRailPosition position;

  /// How long the collapse/expand width animation runs.
  final Duration animationDuration;

  /// The curve of the collapse/expand width animation.
  final Curve animationCurve;

  /// How long a group takes to expand/collapse and its chevron to rotate.
  final Duration groupAnimationDuration;

  /// The curve of the group expand/collapse reveal and its chevron rotation.
  /// Defaults to [Curves.easeOutCubic].
  final Curve groupAnimationCurve;

  /// How long an item's hover feedback (the shadow lift or background tint)
  /// takes to fade in and out. Defaults to 160ms.
  final Duration hoverAnimationDuration;

  /// The curve of the hover feedback fade. Defaults to [Curves.easeOut].
  final Curve hoverAnimationCurve;

  /// The size of item icons in the expanded panel. Defaults to `20`.
  final double iconSize;

  /// The size of item icons in the collapsed rail. Defaults to `22`.
  final double railIconSize;

  /// The height of each button in the collapsed rail. Defaults to `44`.
  final double railItemHeight;

  /// The scale applied to an item while it is pressed. Defaults to `0.97`.
  ///
  /// Set it to `1` to turn the press micro-scale off. [resolve] does exactly
  /// that when the platform asks for reduced motion: a scale is movement, so
  /// shortening its duration is not enough.
  final double pressedScale;

  /// How long the press micro-scale takes to run. Defaults to 140ms.
  final Duration pressAnimationDuration;

  /// Whether section labels are rendered uppercased. Defaults to `true`.
  final bool sectionUppercase;

  /// Padding around the scrolling menu list.
  final EdgeInsetsGeometry contentPadding;

  /// Inner padding of each link/group tile in the expanded panel.
  final EdgeInsetsGeometry itemPadding;

  /// How far a group's child links are indented in the expanded panel, from
  /// the start edge: the left one, or the right one in a right-to-left app.
  final double groupChildIndent;

  /// Padding around the header (the `headerBuilder` content and the collapse
  /// button) in the expanded panel. Defaults to `EdgeInsets.fromLTRB(16, 12,
  /// 8, 8)`; shrink it on short screens, where every pixel of header is one
  /// less for the menu.
  final EdgeInsetsGeometry headerPadding;

  /// Padding around the header in the collapsed rail. Defaults to 12 above and
  /// below. Keep the horizontal part small: the rail is barely wider than its
  /// buttons.
  final EdgeInsetsGeometry railHeaderPadding;

  /// Padding around the search field in the expanded panel. Defaults to
  /// `EdgeInsets.fromLTRB(16, 0, 16, 8)`. The field's own height comes from
  /// `DrawerRail.searchDecoration` (`isDense`, `contentPadding`).
  final EdgeInsetsGeometry searchPadding;

  /// The tallest the footer may grow, in logical pixels. When the
  /// `footerBuilder` content is taller, the footer scrolls inside that height
  /// instead of taking room from the menu. `null` (the default) lets the
  /// footer take its natural height.
  ///
  /// In a window too short for it, the footer shrinks and scrolls together
  /// with `DrawerRail.footerEntries`, whatever this is.
  final double? footerMaxHeight;

  /// The drawer surface color. Defaults to [ColorScheme.surface].
  final Color? backgroundColor;

  /// The fill color of the selected item pill. Defaults to
  /// [ColorScheme.primary].
  final Color? selectedColor;

  /// The foreground color used on top of [selectedColor], including a text
  /// badge's dot on the selected rail item. Defaults to
  /// [ColorScheme.onPrimary].
  final Color? onSelectedColor;

  /// The default icon color for unselected items. Defaults to
  /// [ColorScheme.onSurface].
  final Color? iconColor;

  /// The default label color for unselected items. Defaults to
  /// [ColorScheme.onSurface].
  final Color? labelColor;

  /// The color of section headers. Defaults to [ColorScheme.primary].
  final Color? sectionColor;

  /// The background color of text badges. Defaults to
  /// [ColorScheme.primaryContainer], with [ColorScheme.onPrimaryContainer]
  /// text; a custom color gets black or white text, whichever reads on it.
  final Color? badgeTextColor;

  /// The background color of count badges. Defaults to [ColorScheme.error],
  /// with [ColorScheme.onError] text; a custom color gets black or white text,
  /// whichever reads on it.
  final Color? badgeCountColor;

  /// The background color of collapsed group flyout menus. Defaults to
  /// [ColorScheme.surfaceContainerHigh].
  final Color? menuBackgroundColor;

  /// The fill color of the search field. Defaults to
  /// [ColorScheme.surfaceContainerHigh].
  final Color? searchFillColor;

  /// The color of the drawer's secondary chrome: the collapse/expand and
  /// search buttons, the search field's icon, hint and clear button, a group's
  /// chevron and the "no results" message. Defaults to
  /// [ColorScheme.onSurfaceVariant].
  ///
  /// Until now these could only be recolored by wrapping the drawer in a
  /// [Theme] that overrode the whole [ColorScheme].
  final Color? mutedColor;

  /// The color of the divider above the footer and of the section dividers in
  /// the collapsed rail. Defaults to the ambient [DividerThemeData].
  final Color? dividerColor;

  /// The overlay painted on an item that has keyboard focus. Defaults to the
  /// ambient [ThemeData.focusColor], which can be too faint to see on a dark
  /// drawer in a light app.
  final Color? focusColor;

  /// Which visual feedback an item shows on hover. Defaults to
  /// [DrawerHoverEffect.shadow]. Use [DrawerHoverEffect.none] to disable the
  /// hover effect entirely (the press micro-scale still applies).
  final DrawerHoverEffect hoverEffect;

  /// The color of the soft shadow shown when hovering an item, used when
  /// [hoverEffect] is [DrawerHoverEffect.shadow]. Defaults to a translucent
  /// [ColorScheme.primary].
  final Color? hoverShadowColor;

  /// The background tint shown when hovering an item, used when [hoverEffect]
  /// is [DrawerHoverEffect.highlight]. Defaults to a subtle translucent
  /// [ColorScheme.primary].
  final Color? hoverHighlightColor;

  /// How the collapsed rail expands. With [DrawerActivationMode.hover], moving
  /// the mouse over the rail expands it after [hoverOpenDelay] and leaving
  /// collapses it again after [hoverCloseDelay] — a temporary "peek" that does
  /// not change the pinned [DrawerRailController.collapsed] state. The
  /// collapse/expand button keeps working and pins the state. Defaults to
  /// [DrawerActivationMode.click].
  ///
  /// A peek only ever widens a *collapsed* rail. To also close a drawer the
  /// user left expanded when the pointer leaves, set [railAutoCollapse].
  final DrawerActivationMode railTrigger;

  /// How a [DrawerGroup] opens, both as a flyout in the collapsed rail and
  /// inline in the expanded panel. With [DrawerActivationMode.hover] it opens
  /// after [hoverOpenDelay] and closes after [hoverCloseDelay] once the pointer
  /// leaves the flyout, or for an inline group the drawer, so nothing slides
  /// under a pointer still in the panel — but only if hover opened it, so a
  /// group you opened by clicking stays open. Defaults to
  /// [DrawerActivationMode.click].
  final DrawerActivationMode groupTrigger;

  /// How a [DrawerLink] is activated. With [DrawerActivationMode.hover],
  /// resting the pointer on a link for [hoverSelectDelay] selects it *and* runs
  /// its `onTap` — the same thing a click does, navigation included.
  ///
  /// Use with care: on a dense menu this can navigate away while the user is
  /// only passing the pointer through. The dwell delay exists to make that
  /// unlikely, not impossible. Defaults to [DrawerActivationMode.click].
  final DrawerActivationMode linkTrigger;

  /// How long the pointer must rest before a hover-triggered open fires, for
  /// [railTrigger] and [groupTrigger]. Defaults to 120ms.
  final Duration hoverOpenDelay;

  /// How long after the pointer leaves before a hover-opened rail or group
  /// closes. Long enough to survive crossing the gap between a rail button and
  /// its flyout. Defaults to 220ms.
  final Duration hoverCloseDelay;

  /// How long the pointer must rest on a link before [linkTrigger] activates
  /// it. Deliberately longer than [hoverOpenDelay] because the action
  /// navigates. Defaults to 300ms.
  final Duration hoverSelectDelay;

  /// Whether leaving the drawer with the pointer also collapses a drawer the
  /// user left *expanded*, not just one peeked open from the rail.
  ///
  /// Only has an effect when [railTrigger] is [DrawerActivationMode.hover].
  /// This makes hover symmetric — the drawer opens on enter and closes on exit
  /// — at the cost of taking away a panel the user deliberately pinned open, so
  /// it is opt-in and defaults to `false`. An explicit click on the
  /// collapse/expand button always re-pins the state and wins over hover.
  ///
  /// The close runs after [hoverAutoCollapseDelay], which is longer than
  /// [hoverCloseDelay] precisely because more is at stake.
  final bool railAutoCollapse;

  /// How long after the pointer leaves before [railAutoCollapse] collapses a
  /// pinned-open drawer. Deliberately longer than [hoverCloseDelay] so brushing
  /// past the drawer does not close it. Defaults to 450ms.
  final Duration hoverAutoCollapseDelay;

  /// The cursor shown over anything clickable: links, group headers, rail
  /// buttons and flyout items. Defaults to [SystemMouseCursors.click].
  final MouseCursor clickableCursor;

  /// The cursor shown over the drawer's non-interactive chrome — section
  /// headers, dividers, the background and disabled links — so the pointer
  /// reliably reverts after leaving a clickable item. Defaults to
  /// [SystemMouseCursors.basic].
  final MouseCursor inertCursor;

  /// The shadow cast by the drawer. Defaults to a soft shadow on the outer
  /// edge (see [position]).
  final List<BoxShadow>? shadow;

  /// Base text style for item labels. The color is overridden per state
  /// (selected / danger). Defaults to a semi-bold body style.
  final TextStyle? labelTextStyle;

  /// Text style for the label of the selected item. Falls back to
  /// [labelTextStyle] when null. The color defaults to [onSelectedColor].
  final TextStyle? selectedLabelTextStyle;

  /// Text style for section headers. The color defaults to [sectionColor].
  final TextStyle? sectionTextStyle;

  /// Base text style for badge labels. The color is overridden per context.
  final TextStyle? badgeTextStyle;

  /// The icon of the button that collapses the expanded panel.
  final IconData collapseIcon;

  /// The icon of the button that expands the collapsed rail.
  final IconData expandIcon;

  /// The leading icon of the search field / rail search button.
  final IconData searchIcon;

  /// The icon of the button that clears the search field.
  final IconData clearSearchIcon;

  /// The trailing chevron of an expandable group in the expanded panel. Also
  /// the arrow of `DrawerCollapseButton.toggleWithArrow`.
  final IconData groupTrailingIcon;

  /// The icon of `DrawerCollapseButton.menu`, the button that opens the mode
  /// menu. Defaults to [Icons.view_sidebar_outlined].
  final IconData modeIcon;

  /// The icon of the rail's "more" button (see [railOverflow]). Defaults to
  /// [Icons.more_horiz_rounded].
  final IconData overflowIcon;

  /// Whether a label too long for its line wraps onto the next ones in the
  /// expanded panel, instead of being cut short with an ellipsis. Defaults to
  /// `false`.
  final bool wrapLabels;

  /// Whether the expanded panel narrows to its widest entry, treating
  /// [expandedWidth] as the most it may take. Defaults to `false`, which
  /// always uses [expandedWidth].
  ///
  /// Every entry counts, inside closed groups too, so opening a group never
  /// widens the drawer. The header and footer do not: they are laid out at
  /// whatever width the entries settle on.
  final bool dynamicWidth;

  /// Whether a group's flyout in the collapsed rail starts with the group's
  /// own label, in bold, so the user sees which group they opened. Defaults
  /// to `false`.
  ///
  /// A group with its own `onTap` always gets the header, since that is how
  /// the rail navigates to it; the header is then a link.
  final bool flyoutHeader;

  /// What the collapsed rail does with entries it has no room for. Defaults
  /// to [DrawerRailOverflow.scroll].
  final DrawerRailOverflow railOverflow;

  /// Which version of the drawer's design to draw. Defaults to
  /// [DrawerRailDesign.v1], the drawer as it always was.
  ///
  /// This switches how the drawer draws and moves, not its sizes or colors;
  /// [DrawerRailTheme.version] sets those to match as well.
  final DrawerRailDesign design;

  /// The accent of the drawer's actions: the bar that marks the selected item
  /// in [DrawerRailDesign.v3], and the label and icon of an emphasized link
  /// (`DrawerLink.emphasized`). Defaults to [ColorScheme.primary].
  final Color? indicatorColor;

  /// The space between an item's icon and its label in the expanded panel.
  /// Defaults to `16`.
  final double iconSpacing;

  /// A ready-made preset for pointer-driven apps: the rail expands when the
  /// mouse enters it and collapses again when the pointer leaves.
  ///
  /// Groups stay on click unless [groupTrigger] says otherwise: an inline
  /// group opening on the way to another item pushes that item down.
  ///
  /// [linkTrigger] is deliberately *not* switched to hover — navigating because
  /// the pointer paused over a link is hostile, and impossible to undo with the
  /// keyboard. Opt into it explicitly on [base] if you really want it.
  ///
  /// Layer it over your own styling by passing [base]:
  ///
  /// ```dart
  /// DrawerRail(
  ///   theme: DrawerRailTheme.hoverAdaptive(
  ///     base: const DrawerRailTheme(hoverEffect: DrawerHoverEffect.highlight),
  ///   ),
  ///   // ...
  /// );
  /// ```
  ///
  /// Touch devices never fire hover events, so the click path stays the only
  /// one that runs there — the preset is safe to use unconditionally.
  factory DrawerRailTheme.hoverAdaptive({
    DrawerRailTheme base = const DrawerRailTheme(),
    bool autoCollapse = true,
    DrawerActivationMode groupTrigger = DrawerActivationMode.click,
    Duration? openDelay,
    Duration? closeDelay,
    Duration? autoCollapseDelay,
  }) {
    return base.copyWith(
      railTrigger: DrawerActivationMode.hover,
      groupTrigger: groupTrigger,
      railAutoCollapse: autoCollapse,
      hoverOpenDelay: openDelay,
      hoverCloseDelay: closeDelay,
      hoverAutoCollapseDelay: autoCollapseDelay,
    );
  }

  /// A theme for [design] with that version's own sizes, colors and motion,
  /// layered over [base]: what [base] sets for those is replaced, and the
  /// rest of it is kept.
  ///
  /// v1 and v2 share the classic look, so they only set [design].
  /// [DrawerRailDesign.v3] sets the measured SAP Horizon values — a 256 px
  /// panel and 64 px rail, 32 px rows, 16 px icons, the selected item's
  /// #EBF8FF tint and #0064D9 bar, a 300 ms width transition. Its colors are
  /// Horizon's light theme; with [brightness] dark they are left to the
  /// app's [ColorScheme], and only the shapes and motion apply.
  ///
  /// SAP measures v3 in its compact density, for a mouse. Pass [cozy] on a
  /// touch screen for its cozy density instead: 44 px rows and rail buttons,
  /// big enough for a finger.
  ///
  /// ```dart
  /// DrawerRail(theme: DrawerRailTheme.version(DrawerRailDesign.v3), /* ... */);
  /// ```
  factory DrawerRailTheme.version(
    DrawerRailDesign design, {
    DrawerRailTheme base = const DrawerRailTheme(),
    Brightness brightness = Brightness.light,
    bool cozy = false,
  }) {
    if (design != DrawerRailDesign.v3) return base.copyWith(design: design);
    const ink = Color(0xFF131E29);
    const secondary = Color(0xFF556B82);
    const shadow = Color(0x33223548);
    final themed = base.copyWith(
      design: design,
      expandedWidth: 256,
      railWidth: 64,
      borderRadius: 0,
      itemBorderRadius: 6,
      animationDuration: const Duration(milliseconds: 300),
      animationCurve: Curves.ease,
      iconSize: 16,
      railIconSize: 16,
      railItemHeight: cozy ? 44 : 32,
      iconSpacing: 8,
      pressedScale: 1,
      sectionUppercase: false,
      contentPadding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      itemPadding:
          EdgeInsets.symmetric(horizontal: 16, vertical: cozy ? 14 : 8),
      // A child without an icon lines its label up with its parent's.
      groupChildIndent: 24,
      headerPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      railHeaderPadding: const EdgeInsets.symmetric(vertical: 8),
      searchPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      hoverEffect: DrawerHoverEffect.highlight,
      flyoutHeader: true,
      railOverflow: DrawerRailOverflow.menu,
      shadow: const [
        BoxShadow(color: shadow, blurRadius: 2),
        BoxShadow(color: shadow, blurRadius: 4, offset: Offset(0, 2)),
      ],
      labelTextStyle: const TextStyle(
        fontSize: 14,
        height: 16 / 14,
        fontWeight: FontWeight.w600,
      ),
      sectionTextStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: brightness == Brightness.light ? secondary : null,
      ),
    );
    if (brightness == Brightness.dark) return themed;
    return themed.copyWith(
      // Light only: on a dark surface it was invisible.
      hoverHighlightColor: const Color(0x14223548),
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFEBF8FF),
      onSelectedColor: ink,
      iconColor: ink,
      labelColor: ink,
      sectionColor: secondary,
      mutedColor: secondary,
      dividerColor: const Color(0xFFD9D9D9),
      menuBackgroundColor: Colors.white,
      searchFillColor: const Color(0xFFF5F6F7),
      focusColor: const Color(0x1F0032A5),
      indicatorColor: const Color(0xFF0064D9),
    );
  }

  /// A denser preset — smaller items, paddings and rail — for desktop apps
  /// with long menus, in the spirit of SAP's compact density.
  ///
  /// The sizes it sets override the same ones in [base]; everything else in
  /// [base] is kept. It never grows one: a [base] already smaller, such as
  /// [DrawerRailDesign.v3]'s, keeps its own.
  ///
  /// ```dart
  /// DrawerRail(theme: DrawerRailTheme.compact(), /* ... */);
  /// ```
  factory DrawerRailTheme.compact({
    DrawerRailTheme base = const DrawerRailTheme(),
  }) {
    return base.copyWith(
      railWidth: math.min(base.railWidth, 64),
      railItemHeight: math.min(base.railItemHeight, 36),
      iconSize: math.min(base.iconSize, 18),
      railIconSize: math.min(base.railIconSize, 20),
      itemBorderRadius: math.min(base.itemBorderRadius, 10),
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      itemPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      groupChildIndent: 20,
      headerPadding: const EdgeInsets.fromLTRB(12, 8, 6, 6),
      railHeaderPadding: const EdgeInsets.symmetric(vertical: 8),
      searchPadding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      labelTextStyle:
          (base.labelTextStyle ?? const TextStyle(fontWeight: FontWeight.w600))
              .copyWith(fontSize: 13),
    );
  }

  /// Returns a copy of this theme with the given fields replaced.
  ///
  /// Passing `null` for a field keeps the current value; it never resets one
  /// back to "derive from the [ColorScheme]" — construct a new
  /// [DrawerRailTheme] for that.
  @override
  DrawerRailTheme copyWith({
    double? expandedWidth,
    double? railWidth,
    double? borderRadius,
    double? itemBorderRadius,
    DrawerRailPosition? position,
    Duration? animationDuration,
    Curve? animationCurve,
    Duration? groupAnimationDuration,
    Curve? groupAnimationCurve,
    Duration? hoverAnimationDuration,
    Curve? hoverAnimationCurve,
    double? iconSize,
    double? railIconSize,
    double? railItemHeight,
    double? pressedScale,
    Duration? pressAnimationDuration,
    bool? sectionUppercase,
    EdgeInsetsGeometry? contentPadding,
    EdgeInsetsGeometry? itemPadding,
    double? groupChildIndent,
    EdgeInsetsGeometry? headerPadding,
    EdgeInsetsGeometry? railHeaderPadding,
    EdgeInsetsGeometry? searchPadding,
    double? footerMaxHeight,
    Color? backgroundColor,
    Color? selectedColor,
    Color? onSelectedColor,
    Color? iconColor,
    Color? labelColor,
    Color? sectionColor,
    Color? badgeTextColor,
    Color? badgeCountColor,
    Color? menuBackgroundColor,
    Color? searchFillColor,
    Color? mutedColor,
    Color? dividerColor,
    Color? focusColor,
    DrawerHoverEffect? hoverEffect,
    Color? hoverShadowColor,
    Color? hoverHighlightColor,
    DrawerActivationMode? railTrigger,
    DrawerActivationMode? groupTrigger,
    DrawerActivationMode? linkTrigger,
    bool? railAutoCollapse,
    Duration? hoverOpenDelay,
    Duration? hoverCloseDelay,
    Duration? hoverSelectDelay,
    Duration? hoverAutoCollapseDelay,
    MouseCursor? clickableCursor,
    MouseCursor? inertCursor,
    List<BoxShadow>? shadow,
    TextStyle? labelTextStyle,
    TextStyle? selectedLabelTextStyle,
    TextStyle? sectionTextStyle,
    TextStyle? badgeTextStyle,
    IconData? collapseIcon,
    IconData? expandIcon,
    IconData? searchIcon,
    IconData? clearSearchIcon,
    IconData? groupTrailingIcon,
    IconData? modeIcon,
    IconData? overflowIcon,
    bool? wrapLabels,
    bool? dynamicWidth,
    bool? flyoutHeader,
    DrawerRailOverflow? railOverflow,
    DrawerRailDesign? design,
    Color? indicatorColor,
    double? iconSpacing,
  }) {
    return DrawerRailTheme(
      expandedWidth: expandedWidth ?? this.expandedWidth,
      railWidth: railWidth ?? this.railWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      itemBorderRadius: itemBorderRadius ?? this.itemBorderRadius,
      position: position ?? this.position,
      animationDuration: animationDuration ?? this.animationDuration,
      animationCurve: animationCurve ?? this.animationCurve,
      groupAnimationDuration:
          groupAnimationDuration ?? this.groupAnimationDuration,
      groupAnimationCurve: groupAnimationCurve ?? this.groupAnimationCurve,
      hoverAnimationDuration:
          hoverAnimationDuration ?? this.hoverAnimationDuration,
      hoverAnimationCurve: hoverAnimationCurve ?? this.hoverAnimationCurve,
      iconSize: iconSize ?? this.iconSize,
      railIconSize: railIconSize ?? this.railIconSize,
      railItemHeight: railItemHeight ?? this.railItemHeight,
      pressedScale: pressedScale ?? this.pressedScale,
      pressAnimationDuration:
          pressAnimationDuration ?? this.pressAnimationDuration,
      sectionUppercase: sectionUppercase ?? this.sectionUppercase,
      contentPadding: contentPadding ?? this.contentPadding,
      itemPadding: itemPadding ?? this.itemPadding,
      groupChildIndent: groupChildIndent ?? this.groupChildIndent,
      headerPadding: headerPadding ?? this.headerPadding,
      railHeaderPadding: railHeaderPadding ?? this.railHeaderPadding,
      searchPadding: searchPadding ?? this.searchPadding,
      footerMaxHeight: footerMaxHeight ?? this.footerMaxHeight,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      selectedColor: selectedColor ?? this.selectedColor,
      onSelectedColor: onSelectedColor ?? this.onSelectedColor,
      iconColor: iconColor ?? this.iconColor,
      labelColor: labelColor ?? this.labelColor,
      sectionColor: sectionColor ?? this.sectionColor,
      badgeTextColor: badgeTextColor ?? this.badgeTextColor,
      badgeCountColor: badgeCountColor ?? this.badgeCountColor,
      menuBackgroundColor: menuBackgroundColor ?? this.menuBackgroundColor,
      searchFillColor: searchFillColor ?? this.searchFillColor,
      mutedColor: mutedColor ?? this.mutedColor,
      dividerColor: dividerColor ?? this.dividerColor,
      focusColor: focusColor ?? this.focusColor,
      hoverEffect: hoverEffect ?? this.hoverEffect,
      hoverShadowColor: hoverShadowColor ?? this.hoverShadowColor,
      hoverHighlightColor: hoverHighlightColor ?? this.hoverHighlightColor,
      railTrigger: railTrigger ?? this.railTrigger,
      groupTrigger: groupTrigger ?? this.groupTrigger,
      linkTrigger: linkTrigger ?? this.linkTrigger,
      railAutoCollapse: railAutoCollapse ?? this.railAutoCollapse,
      hoverOpenDelay: hoverOpenDelay ?? this.hoverOpenDelay,
      hoverCloseDelay: hoverCloseDelay ?? this.hoverCloseDelay,
      hoverSelectDelay: hoverSelectDelay ?? this.hoverSelectDelay,
      hoverAutoCollapseDelay:
          hoverAutoCollapseDelay ?? this.hoverAutoCollapseDelay,
      clickableCursor: clickableCursor ?? this.clickableCursor,
      inertCursor: inertCursor ?? this.inertCursor,
      shadow: shadow ?? this.shadow,
      labelTextStyle: labelTextStyle ?? this.labelTextStyle,
      selectedLabelTextStyle:
          selectedLabelTextStyle ?? this.selectedLabelTextStyle,
      sectionTextStyle: sectionTextStyle ?? this.sectionTextStyle,
      badgeTextStyle: badgeTextStyle ?? this.badgeTextStyle,
      collapseIcon: collapseIcon ?? this.collapseIcon,
      expandIcon: expandIcon ?? this.expandIcon,
      searchIcon: searchIcon ?? this.searchIcon,
      clearSearchIcon: clearSearchIcon ?? this.clearSearchIcon,
      groupTrailingIcon: groupTrailingIcon ?? this.groupTrailingIcon,
      modeIcon: modeIcon ?? this.modeIcon,
      overflowIcon: overflowIcon ?? this.overflowIcon,
      wrapLabels: wrapLabels ?? this.wrapLabels,
      dynamicWidth: dynamicWidth ?? this.dynamicWidth,
      flyoutHeader: flyoutHeader ?? this.flyoutHeader,
      railOverflow: railOverflow ?? this.railOverflow,
      design: design ?? this.design,
      indicatorColor: indicatorColor ?? this.indicatorColor,
      iconSpacing: iconSpacing ?? this.iconSpacing,
    );
  }

  /// Blends this theme towards [other], which is how [MaterialApp]'s theme
  /// animation carries the drawer along when the app switches themes.
  ///
  /// Enums, durations, curves, icons, cursors and bools switch halfway. A
  /// `null` color, text style, shadow or [footerMaxHeight] means "use the
  /// default", which has no value to blend towards, so those blend only when
  /// both themes set one and switch halfway otherwise.
  @override
  DrawerRailTheme lerp(
    covariant ThemeExtension<DrawerRailTheme>? other,
    double t,
  ) {
    if (other is! DrawerRailTheme) return this;
    final near = t < 0.5 ? this : other;
    T? lerpIfSet<T>(T? a, T? b, T? Function(T, T, double) lerp) =>
        a == null || b == null ? (t < 0.5 ? a : b) : lerp(a, b, t);

    return DrawerRailTheme(
      expandedWidth: lerpDouble(expandedWidth, other.expandedWidth, t)!,
      railWidth: lerpDouble(railWidth, other.railWidth, t)!,
      borderRadius: lerpDouble(borderRadius, other.borderRadius, t)!,
      itemBorderRadius:
          lerpDouble(itemBorderRadius, other.itemBorderRadius, t)!,
      position: near.position,
      animationDuration: near.animationDuration,
      animationCurve: near.animationCurve,
      groupAnimationDuration: near.groupAnimationDuration,
      groupAnimationCurve: near.groupAnimationCurve,
      hoverAnimationDuration: near.hoverAnimationDuration,
      hoverAnimationCurve: near.hoverAnimationCurve,
      iconSize: lerpDouble(iconSize, other.iconSize, t)!,
      railIconSize: lerpDouble(railIconSize, other.railIconSize, t)!,
      railItemHeight: lerpDouble(railItemHeight, other.railItemHeight, t)!,
      pressedScale: lerpDouble(pressedScale, other.pressedScale, t)!,
      pressAnimationDuration: near.pressAnimationDuration,
      sectionUppercase: near.sectionUppercase,
      contentPadding:
          EdgeInsetsGeometry.lerp(contentPadding, other.contentPadding, t)!,
      itemPadding: EdgeInsetsGeometry.lerp(itemPadding, other.itemPadding, t)!,
      groupChildIndent:
          lerpDouble(groupChildIndent, other.groupChildIndent, t)!,
      headerPadding:
          EdgeInsetsGeometry.lerp(headerPadding, other.headerPadding, t)!,
      railHeaderPadding: EdgeInsetsGeometry.lerp(
        railHeaderPadding,
        other.railHeaderPadding,
        t,
      )!,
      searchPadding:
          EdgeInsetsGeometry.lerp(searchPadding, other.searchPadding, t)!,
      footerMaxHeight:
          lerpIfSet(footerMaxHeight, other.footerMaxHeight, lerpDouble),
      backgroundColor:
          lerpIfSet(backgroundColor, other.backgroundColor, Color.lerp),
      selectedColor: lerpIfSet(selectedColor, other.selectedColor, Color.lerp),
      onSelectedColor:
          lerpIfSet(onSelectedColor, other.onSelectedColor, Color.lerp),
      iconColor: lerpIfSet(iconColor, other.iconColor, Color.lerp),
      labelColor: lerpIfSet(labelColor, other.labelColor, Color.lerp),
      sectionColor: lerpIfSet(sectionColor, other.sectionColor, Color.lerp),
      badgeTextColor:
          lerpIfSet(badgeTextColor, other.badgeTextColor, Color.lerp),
      badgeCountColor:
          lerpIfSet(badgeCountColor, other.badgeCountColor, Color.lerp),
      menuBackgroundColor:
          lerpIfSet(menuBackgroundColor, other.menuBackgroundColor, Color.lerp),
      searchFillColor:
          lerpIfSet(searchFillColor, other.searchFillColor, Color.lerp),
      mutedColor: lerpIfSet(mutedColor, other.mutedColor, Color.lerp),
      dividerColor: lerpIfSet(dividerColor, other.dividerColor, Color.lerp),
      focusColor: lerpIfSet(focusColor, other.focusColor, Color.lerp),
      hoverEffect: near.hoverEffect,
      hoverShadowColor:
          lerpIfSet(hoverShadowColor, other.hoverShadowColor, Color.lerp),
      hoverHighlightColor:
          lerpIfSet(hoverHighlightColor, other.hoverHighlightColor, Color.lerp),
      railTrigger: near.railTrigger,
      groupTrigger: near.groupTrigger,
      linkTrigger: near.linkTrigger,
      railAutoCollapse: near.railAutoCollapse,
      hoverOpenDelay: near.hoverOpenDelay,
      hoverCloseDelay: near.hoverCloseDelay,
      hoverSelectDelay: near.hoverSelectDelay,
      hoverAutoCollapseDelay: near.hoverAutoCollapseDelay,
      clickableCursor: near.clickableCursor,
      inertCursor: near.inertCursor,
      shadow: lerpIfSet(shadow, other.shadow, BoxShadow.lerpList),
      labelTextStyle:
          lerpIfSet(labelTextStyle, other.labelTextStyle, TextStyle.lerp),
      selectedLabelTextStyle: lerpIfSet(
        selectedLabelTextStyle,
        other.selectedLabelTextStyle,
        TextStyle.lerp,
      ),
      sectionTextStyle:
          lerpIfSet(sectionTextStyle, other.sectionTextStyle, TextStyle.lerp),
      badgeTextStyle:
          lerpIfSet(badgeTextStyle, other.badgeTextStyle, TextStyle.lerp),
      collapseIcon: near.collapseIcon,
      expandIcon: near.expandIcon,
      searchIcon: near.searchIcon,
      clearSearchIcon: near.clearSearchIcon,
      groupTrailingIcon: near.groupTrailingIcon,
      modeIcon: near.modeIcon,
      overflowIcon: near.overflowIcon,
      wrapLabels: near.wrapLabels,
      dynamicWidth: near.dynamicWidth,
      flyoutHeader: near.flyoutHeader,
      railOverflow: near.railOverflow,
      design: near.design,
      indicatorColor:
          lerpIfSet(indicatorColor, other.indicatorColor, Color.lerp),
      iconSpacing: lerpDouble(iconSpacing, other.iconSpacing, t)!,
    );
  }

  /// Returns a copy of this theme resolved against [scheme], filling every
  /// nullable value with its default so the widgets can read non-null values.
  ///
  /// When [reduceMotion] is `true` — normally from
  /// [MediaQuery.disableAnimationsOf] — every animation *duration* collapses to
  /// [Duration.zero] so the drawer snaps between states instead of sliding, and
  /// [pressedScale] is forced to `1` so items stop shrinking under the pointer
  /// (a scale is movement, however brief).
  ///
  /// Hover dwell delays are deliberately left alone: they gate an interaction,
  /// not a motion effect, and zeroing them would make the drawer fire on the
  /// slightest pointer movement.
  ResolvedDrawerRailTheme resolve(
    ColorScheme scheme, {
    bool reduceMotion = false,
  }) {
    Duration motion(Duration d) => reduceMotion ? Duration.zero : d;
    // The scheme's "on" colors only suit the scheme's own badge backgrounds:
    // a custom one gets black or white, whichever reads on it.
    Color? onColor(Color? bg) => bg == null
        ? null
        : ThemeData.estimateBrightnessForColor(bg) == Brightness.dark
            ? Colors.white
            : Colors.black;
    // v3 marks the selected item with a tint and a bar in indicatorColor; a
    // primary pill hid that bar, primary too, wherever the app set no colors.
    final v3 = design == DrawerRailDesign.v3;
    final resolvedSelected =
        selectedColor ?? (v3 ? scheme.secondaryContainer : scheme.primary);
    final resolvedOnSelected = onSelectedColor ??
        (v3 ? scheme.onSecondaryContainer : scheme.onPrimary);
    final resolvedLabel = labelColor ?? scheme.onSurface;
    final resolvedSection = sectionColor ?? scheme.primary;
    final baseLabel =
        (labelTextStyle ?? const TextStyle(fontWeight: FontWeight.w600));
    final onRight = position == DrawerRailPosition.right;

    return ResolvedDrawerRailTheme(
      expandedWidth: expandedWidth,
      railWidth: railWidth,
      borderRadius: borderRadius,
      itemBorderRadius: itemBorderRadius,
      position: position,
      animationDuration: motion(animationDuration),
      animationCurve: animationCurve,
      groupAnimationDuration: motion(groupAnimationDuration),
      groupAnimationCurve: groupAnimationCurve,
      hoverAnimationDuration: motion(hoverAnimationDuration),
      hoverAnimationCurve: hoverAnimationCurve,
      iconSize: iconSize,
      railIconSize: railIconSize,
      railItemHeight: railItemHeight,
      // A scale is movement, so reduced motion switches it off outright
      // rather than merely running it faster.
      pressedScale: reduceMotion ? 1 : pressedScale,
      pressAnimationDuration: motion(pressAnimationDuration),
      sectionUppercase: sectionUppercase,
      contentPadding: contentPadding,
      itemPadding: itemPadding,
      groupChildIndent: groupChildIndent,
      headerPadding: headerPadding,
      railHeaderPadding: railHeaderPadding,
      searchPadding: searchPadding,
      footerMaxHeight: footerMaxHeight,
      backgroundColor: backgroundColor ?? scheme.surface,
      selectedColor: resolvedSelected,
      onSelectedColor: resolvedOnSelected,
      iconColor: iconColor ?? scheme.onSurface,
      labelColor: resolvedLabel,
      sectionColor: resolvedSection,
      badgeTextColor: badgeTextColor ?? scheme.primaryContainer,
      onBadgeTextColor: onColor(badgeTextColor) ?? scheme.onPrimaryContainer,
      badgeCountColor: badgeCountColor ?? scheme.error,
      onBadgeCountColor: onColor(badgeCountColor) ?? scheme.onError,
      mutedColor: mutedColor ?? scheme.onSurfaceVariant,
      dividerColor: dividerColor,
      focusColor: focusColor,
      errorColor: scheme.error,
      menuBackgroundColor: menuBackgroundColor ?? scheme.surfaceContainerHigh,
      searchFillColor: searchFillColor ?? scheme.surfaceContainerHigh,
      hoverEffect: hoverEffect,
      hoverShadowColor:
          hoverShadowColor ?? scheme.primary.withValues(alpha: 0.12),
      hoverHighlightColor:
          hoverHighlightColor ?? scheme.primary.withValues(alpha: 0.08),
      railTrigger: railTrigger,
      groupTrigger: groupTrigger,
      linkTrigger: linkTrigger,
      railAutoCollapse: railAutoCollapse,
      hoverOpenDelay: hoverOpenDelay,
      hoverCloseDelay: hoverCloseDelay,
      hoverSelectDelay: hoverSelectDelay,
      hoverAutoCollapseDelay: hoverAutoCollapseDelay,
      clickableCursor: clickableCursor,
      inertCursor: inertCursor,
      labelTextStyle: baseLabel,
      selectedLabelTextStyle: selectedLabelTextStyle ?? baseLabel,
      sectionTextStyle: (sectionTextStyle ??
              const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 11,
                letterSpacing: 1.0,
              ))
          .copyWith(color: sectionTextStyle?.color ?? resolvedSection),
      badgeTextStyle: badgeTextStyle ??
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
      collapseIcon: collapseIcon,
      expandIcon: expandIcon,
      searchIcon: searchIcon,
      clearSearchIcon: clearSearchIcon,
      groupTrailingIcon: groupTrailingIcon,
      modeIcon: modeIcon,
      overflowIcon: overflowIcon,
      wrapLabels: wrapLabels,
      dynamicWidth: dynamicWidth,
      flyoutHeader: flyoutHeader,
      railOverflow: railOverflow,
      design: design,
      indicatorColor: indicatorColor ?? scheme.primary,
      iconSpacing: iconSpacing,
      shadow: shadow ??
          [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: Offset(onRight ? -2 : 2, 0),
            ),
          ],
    );
  }
}

/// A fully resolved [DrawerRailTheme] with no nullable values, produced by
/// [DrawerRailTheme.resolve]. This is an internal convenience the drawer
/// widgets read from; you normally construct a [DrawerRailTheme] instead.
@immutable
class ResolvedDrawerRailTheme {
  /// Creates a resolved theme. Prefer [DrawerRailTheme.resolve] over calling
  /// this directly.
  const ResolvedDrawerRailTheme({
    required this.expandedWidth,
    required this.railWidth,
    required this.borderRadius,
    required this.itemBorderRadius,
    required this.position,
    required this.animationDuration,
    required this.animationCurve,
    required this.groupAnimationDuration,
    required this.groupAnimationCurve,
    required this.hoverAnimationDuration,
    required this.hoverAnimationCurve,
    required this.iconSize,
    required this.railIconSize,
    required this.railItemHeight,
    required this.pressedScale,
    required this.pressAnimationDuration,
    required this.sectionUppercase,
    required this.contentPadding,
    required this.itemPadding,
    required this.groupChildIndent,
    required this.headerPadding,
    required this.railHeaderPadding,
    required this.searchPadding,
    this.footerMaxHeight,
    required this.backgroundColor,
    required this.selectedColor,
    required this.onSelectedColor,
    required this.iconColor,
    required this.labelColor,
    required this.sectionColor,
    required this.badgeTextColor,
    required this.onBadgeTextColor,
    required this.badgeCountColor,
    required this.onBadgeCountColor,
    required this.mutedColor,
    this.dividerColor,
    this.focusColor,
    required this.errorColor,
    required this.menuBackgroundColor,
    required this.searchFillColor,
    required this.hoverEffect,
    required this.hoverShadowColor,
    required this.hoverHighlightColor,
    required this.railTrigger,
    required this.groupTrigger,
    required this.linkTrigger,
    required this.railAutoCollapse,
    required this.hoverOpenDelay,
    required this.hoverCloseDelay,
    required this.hoverSelectDelay,
    required this.hoverAutoCollapseDelay,
    required this.clickableCursor,
    required this.inertCursor,
    required this.labelTextStyle,
    required this.selectedLabelTextStyle,
    required this.sectionTextStyle,
    required this.badgeTextStyle,
    required this.collapseIcon,
    required this.expandIcon,
    required this.searchIcon,
    required this.clearSearchIcon,
    required this.groupTrailingIcon,
    required this.modeIcon,
    required this.overflowIcon,
    required this.wrapLabels,
    required this.dynamicWidth,
    required this.flyoutHeader,
    required this.railOverflow,
    required this.design,
    required this.indicatorColor,
    required this.iconSpacing,
    required this.shadow,
  });

  /// See [DrawerRailTheme.expandedWidth].
  final double expandedWidth;

  /// See [DrawerRailTheme.railWidth].
  final double railWidth;

  /// See [DrawerRailTheme.borderRadius].
  final double borderRadius;

  /// See [DrawerRailTheme.itemBorderRadius].
  final double itemBorderRadius;

  /// See [DrawerRailTheme.position].
  final DrawerRailPosition position;

  /// See [DrawerRailTheme.animationDuration].
  final Duration animationDuration;

  /// See [DrawerRailTheme.animationCurve].
  final Curve animationCurve;

  /// See [DrawerRailTheme.groupAnimationDuration].
  final Duration groupAnimationDuration;

  /// See [DrawerRailTheme.groupAnimationCurve].
  final Curve groupAnimationCurve;

  /// See [DrawerRailTheme.hoverAnimationDuration].
  final Duration hoverAnimationDuration;

  /// See [DrawerRailTheme.hoverAnimationCurve].
  final Curve hoverAnimationCurve;

  /// See [DrawerRailTheme.iconSize].
  final double iconSize;

  /// See [DrawerRailTheme.railIconSize].
  final double railIconSize;

  /// See [DrawerRailTheme.railItemHeight].
  final double railItemHeight;

  /// See [DrawerRailTheme.pressedScale]. Resolves to `1` under reduced motion.
  final double pressedScale;

  /// See [DrawerRailTheme.pressAnimationDuration].
  final Duration pressAnimationDuration;

  /// See [DrawerRailTheme.sectionUppercase].
  final bool sectionUppercase;

  /// See [DrawerRailTheme.contentPadding].
  final EdgeInsetsGeometry contentPadding;

  /// See [DrawerRailTheme.itemPadding].
  final EdgeInsetsGeometry itemPadding;

  /// See [DrawerRailTheme.groupChildIndent].
  final double groupChildIndent;

  /// See [DrawerRailTheme.headerPadding].
  final EdgeInsetsGeometry headerPadding;

  /// See [DrawerRailTheme.railHeaderPadding].
  final EdgeInsetsGeometry railHeaderPadding;

  /// See [DrawerRailTheme.searchPadding].
  final EdgeInsetsGeometry searchPadding;

  /// See [DrawerRailTheme.footerMaxHeight].
  final double? footerMaxHeight;

  /// The resolved drawer surface color.
  final Color backgroundColor;

  /// The resolved selected-pill color.
  final Color selectedColor;

  /// The resolved foreground color on the selected pill.
  final Color onSelectedColor;

  /// The resolved default icon color.
  final Color iconColor;

  /// The resolved default label color.
  final Color labelColor;

  /// The resolved section-header color.
  final Color sectionColor;

  /// The resolved text-badge background color.
  final Color badgeTextColor;

  /// The resolved text-badge foreground color.
  final Color onBadgeTextColor;

  /// The resolved count-badge background color.
  final Color badgeCountColor;

  /// The resolved count-badge foreground color.
  final Color onBadgeCountColor;

  /// See [DrawerRailTheme.mutedColor].
  final Color mutedColor;

  /// The old name of [mutedColor], from before it could be themed.
  @Deprecated('Use mutedColor, which DrawerRailTheme.mutedColor now sets.')
  Color get surfaceVariantColor => mutedColor;

  /// See [DrawerRailTheme.dividerColor]. `null` defers to the ambient
  /// [DividerThemeData].
  final Color? dividerColor;

  /// See [DrawerRailTheme.focusColor]. `null` defers to the ambient
  /// [ThemeData.focusColor].
  final Color? focusColor;

  /// The error color, used for [DrawerLink.danger] items.
  final Color errorColor;

  /// The background color of collapsed group flyout menus.
  final Color menuBackgroundColor;

  /// The fill color of the search field.
  final Color searchFillColor;

  /// See [DrawerRailTheme.hoverEffect].
  final DrawerHoverEffect hoverEffect;

  /// The resolved hover shadow color.
  final Color hoverShadowColor;

  /// The resolved hover highlight color.
  final Color hoverHighlightColor;

  /// See [DrawerRailTheme.railTrigger].
  final DrawerActivationMode railTrigger;

  /// See [DrawerRailTheme.groupTrigger].
  final DrawerActivationMode groupTrigger;

  /// See [DrawerRailTheme.linkTrigger].
  final DrawerActivationMode linkTrigger;

  /// See [DrawerRailTheme.hoverOpenDelay].
  final Duration hoverOpenDelay;

  /// See [DrawerRailTheme.hoverCloseDelay].
  final Duration hoverCloseDelay;

  /// See [DrawerRailTheme.hoverSelectDelay].
  final Duration hoverSelectDelay;

  /// See [DrawerRailTheme.railAutoCollapse].
  final bool railAutoCollapse;

  /// See [DrawerRailTheme.hoverAutoCollapseDelay].
  final Duration hoverAutoCollapseDelay;

  /// See [DrawerRailTheme.clickableCursor].
  final MouseCursor clickableCursor;

  /// See [DrawerRailTheme.inertCursor].
  final MouseCursor inertCursor;

  /// The resolved base label style (color applied per state).
  final TextStyle labelTextStyle;

  /// The resolved selected-label style (color applied per state).
  final TextStyle selectedLabelTextStyle;

  /// The resolved, fully-colored section-header style.
  final TextStyle sectionTextStyle;

  /// The resolved base badge style (color applied per context).
  final TextStyle badgeTextStyle;

  /// See [DrawerRailTheme.collapseIcon].
  final IconData collapseIcon;

  /// See [DrawerRailTheme.expandIcon].
  final IconData expandIcon;

  /// See [DrawerRailTheme.searchIcon].
  final IconData searchIcon;

  /// See [DrawerRailTheme.clearSearchIcon].
  final IconData clearSearchIcon;

  /// See [DrawerRailTheme.groupTrailingIcon].
  final IconData groupTrailingIcon;

  /// See [DrawerRailTheme.modeIcon].
  final IconData modeIcon;

  /// See [DrawerRailTheme.overflowIcon].
  final IconData overflowIcon;

  /// See [DrawerRailTheme.wrapLabels].
  final bool wrapLabels;

  /// See [DrawerRailTheme.dynamicWidth].
  final bool dynamicWidth;

  /// See [DrawerRailTheme.flyoutHeader].
  final bool flyoutHeader;

  /// See [DrawerRailTheme.railOverflow].
  final DrawerRailOverflow railOverflow;

  /// See [DrawerRailTheme.design].
  final DrawerRailDesign design;

  /// See [DrawerRailTheme.indicatorColor].
  final Color indicatorColor;

  /// See [DrawerRailTheme.iconSpacing].
  final double iconSpacing;

  /// Whether this is the SAP Horizon design, [DrawerRailDesign.v3].
  bool get horizon => design == DrawerRailDesign.v3;

  /// A rail button's inset across its slot in the rail. Horizon's buttons
  /// fill the slot.
  double get railInset => horizon ? 0 : 10;

  /// A rail button's margin above and below it.
  double get railGap => horizon ? 2 : 3;

  /// The space below each item in the panel.
  double get itemGap => horizon ? 4 : 2;

  /// Whether the drawer moves the v2 way, easing between its shapes.
  bool get fluid => design != DrawerRailDesign.v1;

  /// The resolved drawer shadow.
  final List<BoxShadow> shadow;
}
