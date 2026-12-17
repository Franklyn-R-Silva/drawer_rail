// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// User-facing strings used by [DrawerRail].
///
/// The defaults are in English. Pass a translated instance to localize the
/// drawer's built-in chrome (search field, tooltips, empty state) without
/// wiring up a full localization delegate.
///
/// ```dart
/// DrawerRail(
///   labels: const DrawerRailLabels(
///     searchHint: 'Buscar...',
///     noResults: 'Nenhum resultado',
///     expandTooltip: 'Expandir',
///     collapseTooltip: 'Recolher',
///   ),
///   // ...
/// );
/// ```
@immutable
class DrawerRailLabels {
  /// Creates a set of labels. All parameters have English defaults.
  const DrawerRailLabels({
    this.searchHint = 'Search...',
    this.noResults = 'No results found',
    this.expandTooltip = 'Expand',
    this.collapseTooltip = 'Collapse',
    this.searchTooltip = 'Search',
    this.clearSearchTooltip = 'Clear search',
    this.modeTooltip = 'Sidebar',
    this.modeExpanded = 'Expanded',
    this.modeCollapsed = 'Collapsed',
    this.modeExpandOnHover = 'Expand on hover',
    this.moreTooltip = 'More',
  });

  /// Labels taken from [MaterialLocalizations], so an app that already uses
  /// `flutter_localizations` gets the search, clear and expand/collapse strings in
  /// its own language. Material has no string for [noResults] or for the mode
  /// menu; pass yours.
  ///
  /// ```dart
  /// labels: DrawerRailLabels.fromMaterial(
  ///   MaterialLocalizations.of(context),
  ///   noResults: AppLocalizations.of(context).noResults,
  /// ),
  /// ```
  factory DrawerRailLabels.fromMaterial(
    MaterialLocalizations l, {
    String noResults = 'No results found',
  }) =>
      DrawerRailLabels(
        searchHint: l.searchFieldLabel,
        searchTooltip: l.searchFieldLabel,
        // Material names the pair from the icon's side: a collapsed icon's
        // hint is "Expand".
        expandTooltip: l.collapsedIconTapHint,
        collapseTooltip: l.expandedIconTapHint,
        clearSearchTooltip: l.clearButtonTooltip,
        moreTooltip: l.moreButtonTooltip,
        noResults: noResults,
      );

  /// Placeholder shown in the search field.
  final String searchHint;

  /// Message shown when a search matches no entries.
  final String noResults;

  /// Tooltip for the button that expands the collapsed rail.
  final String expandTooltip;

  /// Tooltip for the button that collapses the expanded panel.
  final String collapseTooltip;

  /// Tooltip for the search icon shown on the collapsed rail.
  final String searchTooltip;

  /// Tooltip and screen-reader label for the button that clears the search
  /// field.
  final String clearSearchTooltip;

  /// Tooltip of the button that opens the mode menu, and of the arrow beside
  /// the collapse button (see `DrawerRail.collapseButton`).
  final String modeTooltip;

  /// The mode menu's entry for [DrawerRailMode.expanded].
  final String modeExpanded;

  /// The mode menu's entry for [DrawerRailMode.collapsed].
  final String modeCollapsed;

  /// The mode menu's entry for [DrawerRailMode.expandOnHover].
  final String modeExpandOnHover;

  /// Tooltip of the rail button that holds the entries the rail has no room
  /// for (see `DrawerRailTheme.railOverflow`).
  final String moreTooltip;

  /// Returns a copy of these labels with the given strings replaced.
  DrawerRailLabels copyWith({
    String? searchHint,
    String? noResults,
    String? expandTooltip,
    String? collapseTooltip,
    String? searchTooltip,
    String? clearSearchTooltip,
    String? modeTooltip,
    String? modeExpanded,
    String? modeCollapsed,
    String? modeExpandOnHover,
    String? moreTooltip,
  }) {
    return DrawerRailLabels(
      searchHint: searchHint ?? this.searchHint,
      noResults: noResults ?? this.noResults,
      expandTooltip: expandTooltip ?? this.expandTooltip,
      collapseTooltip: collapseTooltip ?? this.collapseTooltip,
      searchTooltip: searchTooltip ?? this.searchTooltip,
      clearSearchTooltip: clearSearchTooltip ?? this.clearSearchTooltip,
      modeTooltip: modeTooltip ?? this.modeTooltip,
      modeExpanded: modeExpanded ?? this.modeExpanded,
      modeCollapsed: modeCollapsed ?? this.modeCollapsed,
      modeExpandOnHover: modeExpandOnHover ?? this.modeExpandOnHover,
      moreTooltip: moreTooltip ?? this.moreTooltip,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DrawerRailLabels &&
          other.searchHint == searchHint &&
          other.noResults == noResults &&
          other.expandTooltip == expandTooltip &&
          other.collapseTooltip == collapseTooltip &&
          other.searchTooltip == searchTooltip &&
          other.clearSearchTooltip == clearSearchTooltip &&
          other.modeTooltip == modeTooltip &&
          other.modeExpanded == modeExpanded &&
          other.modeCollapsed == modeCollapsed &&
          other.modeExpandOnHover == modeExpandOnHover &&
          other.moreTooltip == moreTooltip;

  @override
  int get hashCode => Object.hash(
        searchHint,
        noResults,
        expandTooltip,
        collapseTooltip,
        searchTooltip,
        clearSearchTooltip,
        modeTooltip,
        modeExpanded,
        modeCollapsed,
        modeExpandOnHover,
        moreTooltip,
      );
}
