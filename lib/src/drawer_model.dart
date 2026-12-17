// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// A badge shown on a drawer entry.
///
/// A badge is either a short text label — for example `"New"` — created with
/// [DrawerBadge.text], or a numeric counter created with [DrawerBadge.count].
/// Count badges are automatically hidden when the value is `0` and are clamped
/// to `"99+"` above 99.
@immutable
class DrawerBadge {
  /// Creates a text badge, e.g. `DrawerBadge.text('New')`.
  const DrawerBadge.text(this.text) : count = null;

  /// Creates a numeric badge, e.g. `DrawerBadge.count(4)`.
  ///
  /// The badge is hidden when [count] is `0` or negative.
  const DrawerBadge.count(this.count) : text = null;

  /// The literal text of a text badge, or `null` for a count badge.
  final String? text;

  /// The value of a count badge, or `null` for a text badge.
  final int? count;

  /// The visible label, or `null` when a count badge should be hidden.
  ///
  /// Counts greater than 99 render as `"99+"`.
  String? get label {
    if (text != null) return text;
    final c = count ?? 0;
    return c > 0 ? (c > 99 ? '99+' : '$c') : null;
  }

  /// Whether this badge represents a numeric count (as opposed to plain text).
  ///
  /// Count badges are rendered with an accent color to draw attention (see
  /// `DrawerRailTheme.badgeCountColor`).
  bool get isCount => count != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DrawerBadge && other.text == text && other.count == count;

  @override
  int get hashCode => Object.hash(text, count);

  @override
  String toString() =>
      isCount ? 'DrawerBadge.count($count)' : 'DrawerBadge.text($text)';
}

/// The base class for everything that can appear in a [DrawerRail].
///
/// This type is `sealed`, so callers must build the drawer out of one of its
/// three concrete subtypes: [DrawerSection], [DrawerLink] or [DrawerGroup].
/// Being sealed also lets the drawer switch over entries exhaustively.
sealed class DrawerEntry {
  const DrawerEntry();
}

/// A non-interactive section label used to group entries, for example
/// `"ACCOUNT"` or `"ANALYSIS"`.
///
/// In the expanded panel it renders as an uppercase caption; in the collapsed
/// rail it renders as a thin divider.
class DrawerSection extends DrawerEntry {
  /// Creates a section header with the given [label].
  const DrawerSection(this.label);

  /// The text shown for this section (rendered uppercased in the panel).
  final String label;
}

/// An entry the user can act on — a [DrawerLink] or a [DrawerGroup] — and
/// so the only kind a group can hold.
///
/// The [id] must be unique across the whole drawer, nested items included.
sealed class DrawerItem extends DrawerEntry {
  const DrawerItem();

  /// A stable, unique identifier.
  String get id;

  /// The leading icon, or `null` for a text-only item.
  ///
  /// A top-level item without one shows its first letter in the collapsed
  /// rail, where there is no room for its label.
  IconData? get icon;

  /// The icon shown instead of [icon] while the item is selected — or, for a
  /// group, while something inside it is. Falls back to [icon].
  IconData? get selectedIcon;

  /// The visible label.
  String get label;

  /// An optional badge (text or count) shown at the trailing edge.
  DrawerBadge? get badge;
}

/// A tappable destination in the drawer.
///
/// [onTap] receives the drawer's own [BuildContext] and is responsible for the
/// navigation (or any other side effect). The [id] must be unique across the
/// whole entry list; it is what the drawer uses to mark the selected item.
class DrawerLink extends DrawerItem {
  /// Creates a link entry.
  const DrawerLink({
    required this.id,
    this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.danger = false,
    this.selectedIcon,
    this.enabled = true,
    this.emphasized = false,
  });

  @override
  final String id;

  @override
  final IconData? icon;

  @override
  final IconData? selectedIcon;

  @override
  final String label;

  /// Called with the drawer's context when the link is tapped.
  final void Function(BuildContext context) onTap;

  @override
  final DrawerBadge? badge;

  /// Whether this link uses destructive styling (e.g. "Sign out"), tinting the
  /// icon and label with the error color.
  final bool danger;

  /// Whether the link can be opened. Defaults to `true`.
  ///
  /// A disabled link is still shown, muted, for a destination the user cannot
  /// open yet (behind a plan, a permission or a feature flag): tapping it,
  /// resting on it under hover activation, or choosing it from the search does
  /// nothing, and it is not a keyboard focus stop.
  final bool enabled;

  /// Whether the link is drawn as an action — outlined, with its label and
  /// icon in `DrawerRailTheme.indicatorColor` — rather than as a destination:
  /// a "Create" or "New ticket" among the footer entries, say, like SAP's
  /// Quick Create. Defaults to `false`.
  final bool emphasized;
}

/// An expandable group of [DrawerItem]s, for example `"Reports"` containing
/// several report screens.
///
/// When the drawer is expanded the group expands inline; when the drawer is
/// collapsed to the rail the group opens as a flyout menu anchored to its icon.
///
/// A group can hold other groups, for a second and third level of navigation:
/// they expand inline under it in the panel, and open as submenus of its
/// flyout in the rail.
///
/// Give it an [onTap] and the group is a destination of its own as well: its
/// label navigates, and only its chevron expands it.
class DrawerGroup extends DrawerItem {
  /// Creates a group entry with the given [children].
  const DrawerGroup({
    required this.id,
    this.icon,
    required this.label,
    required this.children,
    this.badge,
    this.selectedIcon,
    this.onTap,
  });

  @override
  final String id;

  @override
  final IconData? icon;

  @override
  final IconData? selectedIcon;

  /// Whether the item with [id] is somewhere inside this group, at any depth.
  bool contains(String? id) =>
      id != null &&
      children.any(
        (c) => c.id == id || (c is DrawerGroup && c.contains(id)),
      );

  @override
  final String label;

  /// The items revealed when the group is open: links, or groups of their own.
  final List<DrawerItem> children;

  @override
  final DrawerBadge? badge;

  /// Called with the drawer's context when the group's label is tapped, which
  /// makes the group a destination as well as a container: it is then
  /// selected by its own [id], and only its chevron opens and closes it. In
  /// the collapsed rail its flyout gets a header that navigates.
  ///
  /// `null` (the default) keeps the whole header a toggle.
  final void Function(BuildContext context)? onTap;
}
