part of 'drawer_rail.dart';

/// An optional top bar for an app laid out around a [DrawerRail], after SAP
/// Fiori's shell bar: a menu button that collapses and expands the drawer,
/// then a logo and a title, and a search field and actions at the end.
///
/// It is a [PreferredSizeWidget], so it goes in [Scaffold.appBar] *instead
/// of* an [AppBar] — one bar, not two — with the drawer in a [Row] below it.
/// Its menu button replaces the drawer's own, so give the drawer
/// `collapseButton: DrawerCollapseButton.none`; and move the logo out of the
/// drawer's header into [logo].
///
/// It adapts to its width: the menu button sits centered over the rail's
/// icons, the gutters grow from a phone to a desktop, and below
/// [searchCollapseWidth] the search field folds into a button that opens it
/// across the bar.
///
/// Everything in it is a slot or an override. Its colors default to the
/// drawer's theme, so the bar and the drawer meet as one frame.
///
/// ```dart
/// Scaffold(
///   appBar: DrawerRailShellBar(
///     controller: controller,
///     logo: Image.asset('assets/logo.png', height: 28),
///     title: const Text('My app'),
///     actions: [
///       IconButton(icon: const Icon(Icons.help_outline), onPressed: help),
///     ],
///   ),
///   body: Row(
///     children: [
///       DrawerRail(
///         controller: controller,
///         entries: entries,
///         collapseButton: DrawerCollapseButton.none,
///       ),
///       const Expanded(child: Content()),
///     ],
///   ),
/// );
/// ```
class DrawerRailShellBar extends StatefulWidget implements PreferredSizeWidget {
  /// Creates a shell bar.
  const DrawerRailShellBar({
    super.key,
    this.controller,
    this.collapseButton = DrawerCollapseButton.toggle,
    this.menuIcon = Icons.menu_rounded,
    this.logo,
    this.title,
    this.search,
    this.searchMaxWidth = 400,
    this.searchCollapseWidth = 600,
    this.actions = const [],
    this.theme,
    this.labels = const DrawerRailLabels(),
    this.height = 52,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.shadow,
  });

  /// The drawer's controller. With one, the bar starts with a menu button
  /// that collapses and expands the drawer; without one, it has none.
  final DrawerRailController? controller;

  /// The shape of the menu button, as for [DrawerRail.collapseButton]: a
  /// plain toggle by default, or one that also offers the mode menu.
  /// [DrawerCollapseButton.none] leaves it out.
  final DrawerCollapseButton collapseButton;

  /// The menu button's icon. [DrawerCollapseButton.menu] shows
  /// [DrawerRailTheme.modeIcon] instead, as in the drawer.
  final IconData menuIcon;

  /// The product's logo, after the menu button.
  final Widget? logo;

  /// The product's name, after the logo: a [Text], or a row with whatever
  /// goes beside it — a "Trial" tag, a line of status. Bold in
  /// [foregroundColor] unless it sets its own style.
  final Widget? title;

  /// A search field, at the end, before [actions].
  final Widget? search;

  /// The widest [search] may grow. It takes less on a narrow screen.
  final double searchMaxWidth;

  /// Below this width of the bar — a phone — [search] folds into a search
  /// button, and opens across the whole bar when pressed, so the title keeps
  /// its room. `0` keeps the field in place at every width.
  final double searchCollapseWidth;

  /// The buttons at the end: notifications, help, the user's avatar, an app
  /// switcher. Their icons take [foregroundColor] unless they set their own.
  final List<Widget> actions;

  /// The drawer's theme, for the bar's default colors, the width of the slot
  /// its menu button is centered in, and its mode menu. Pass the drawer's
  /// own. Without one, the [DrawerRailTheme] in [ThemeData.extensions] is
  /// used, as the drawer does.
  final DrawerRailTheme? theme;

  /// The tooltips of the menu button, the search button and the entries of
  /// the mode menu.
  final DrawerRailLabels labels;

  /// The bar's height, not counting the status bar above it on a phone.
  /// Defaults to `52`, SAP's.
  final double height;

  /// The padding at the bar's start and end. Defaults to gutters that grow
  /// with the bar: 4 px under 600 wide, 8 under 1024, 16 from there; and
  /// none at the start when the menu button's slot already lines it up with
  /// the rail.
  final EdgeInsetsGeometry? padding;

  /// The bar's color. Defaults to the drawer's background.
  final Color? backgroundColor;

  /// The color of the title and of the icons in the bar. Defaults to the
  /// drawer's label color.
  final Color? foregroundColor;

  /// The shadow under the bar. Defaults to a soft one, like SAP Horizon's;
  /// pass `[]` for a flat bar.
  final List<BoxShadow>? shadow;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  State<DrawerRailShellBar> createState() => _DrawerRailShellBarState();
}

class _DrawerRailShellBarState extends State<DrawerRailShellBar> {
  /// Whether the folded search is open across the bar.
  bool _searching = false;
  final _searchScope = FocusScopeNode(debugLabel: 'DrawerRailShellBar search');

  @override
  void dispose() {
    _searchScope.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searching = true);
    // Straight into the field: the button was pressed to type.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _searchScope
        ..requestFocus()
        ..nextFocus();
    });
  }

  void _closeSearch() => setState(() => _searching = false);

  @override
  Widget build(BuildContext context) {
    final app = Theme.of(context);
    final resolved = (widget.theme ??
            app.extension<DrawerRailTheme>() ??
            const DrawerRailTheme())
        .resolve(
      app.colorScheme,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    );
    final bg = widget.backgroundColor ?? resolved.backgroundColor;
    final fg = widget.foregroundColor ?? resolved.labelColor;
    final dark = ThemeData.estimateBrightnessForColor(bg) == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Status bar icons that read against the bar, as an AppBar sets them.
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            boxShadow: widget.shadow ?? _shellShadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: widget.height,
                child: IconTheme.merge(
                  data: IconThemeData(color: fg),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: fg),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: LayoutBuilder(
                      builder: (context, constraints) =>
                          _row(constraints.maxWidth, resolved, fg),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The bar's contents, laid out for a bar [width] wide.
  Widget _row(double width, ResolvedDrawerRailTheme theme, Color fg) {
    final controller = widget.controller;
    final search = widget.search;
    final hasMenu = controller != null &&
        widget.collapseButton != DrawerCollapseButton.none;
    final gutter = width < 600
        ? 4.0
        : width < 1024
            ? 8.0
            : 16.0;
    // Over the rail, on whichever side of the screen the drawer is.
    final menuAtStart = (theme.position == DrawerRailPosition.right) ==
        (Directionality.of(context) == TextDirection.rtl);
    final padding = widget.padding ??
        EdgeInsetsDirectional.only(
          start: hasMenu && menuAtStart ? 0 : gutter,
          end: hasMenu && !menuAtStart ? 0 : gutter,
        );
    final folded = search != null && width < widget.searchCollapseWidth;

    // The folded search, open: the field across the bar, and a way back.
    if (folded && _searching) {
      return Padding(
        padding: padding,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): _closeSearch,
          },
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                color: fg,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: _closeSearch,
              ),
              Expanded(
                child: FocusScope(node: _searchScope, child: search),
              ),
            ],
          ),
        ),
      );
    }

    final title = widget.title;
    final Widget? styledTitle = title == null
        ? null
        : Semantics(
            header: true,
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              child: title,
            ),
          );
    final showField = search != null && !folded;
    // As wide as the rail, so the button sits over its icons.
    final menu = !hasMenu
        ? null
        : SizedBox(
            width: theme.railWidth,
            child: Center(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => _menuButton(controller, theme, fg),
              ),
            ),
          );
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (menu != null && menuAtStart) menu,
          if (widget.logo != null)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: hasMenu && menuAtStart ? 0 : 8,
                end: 8,
              ),
              child: widget.logo,
            ),
          // Without a field beside it, the title takes the room there is.
          if (styledTitle != null)
            showField
                ? Flexible(child: styledTitle)
                : Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: styledTitle,
                    ),
                  )
          else if (!showField)
            const Spacer(),
          if (showField)
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(maxWidth: widget.searchMaxWidth),
                    child: search,
                  ),
                ),
              ),
            ),
          if (folded)
            IconButton(
              tooltip: widget.labels.searchTooltip,
              color: fg,
              icon: Icon(theme.searchIcon),
              onPressed: _openSearch,
            ),
          ...widget.actions,
          if (menu != null && !menuAtStart) menu,
        ],
      ),
    );
  }

  /// The button that collapses and expands the drawer, in the shape
  /// [DrawerRailShellBar.collapseButton] asks for.
  Widget _menuButton(
    DrawerRailController controller,
    ResolvedDrawerRailTheme theme,
    Color fg,
  ) {
    final labels = widget.labels;
    final collapsed = controller.railCollapsed;
    Widget toggle({VoidCallback? onLongPress}) => IconButton(
          tooltip: collapsed ? labels.expandTooltip : labels.collapseTooltip,
          color: fg,
          icon: Icon(widget.menuIcon),
          onLongPress: onLongPress,
          onPressed: () => controller.setCollapsed(!collapsed),
        );
    final style = widget.collapseButton;
    if (style == DrawerCollapseButton.toggle) return toggle();
    final hover = theme.railTrigger == DrawerActivationMode.hover;
    return _ModeButton(
      style: style,
      toggle: toggle,
      mode: _menuMode(controller, hoverByDefault: hover),
      theme: theme,
      labels: labels,
      color: fg,
      onSelect: (mode) =>
          controller.setMode(mode, expandOnHoverByDefault: hover),
      // The menu opens over the content, not the drawer, so there is no
      // hover to hold the drawer open against.
      onMenuOpenChanged: (_) {},
    );
  }
}

/// The shell bar's default shadow, after SAP Horizon's header shadow.
const List<BoxShadow> _shellShadow = [
  BoxShadow(color: Color(0x26223548), blurRadius: 2),
  BoxShadow(color: Color(0x26223548), blurRadius: 4, offset: Offset(0, 2)),
];
