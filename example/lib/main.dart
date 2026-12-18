import 'package:drawer_rail/drawer_rail.dart';
// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(const ExampleApp());

/// Root of the example app. Owns the theme mode so the drawer's footer toggle
/// can flip the whole app between light and dark.
class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  ThemeMode _mode = ThemeMode.light;

  void _toggleTheme() => setState(
        () =>
            _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
      );

  // Black and white: the drawer's own colors come from the scheme, so a
  // monochrome scheme gives a monochrome drawer.
  static ThemeData _theme(Brightness brightness) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
        ),
        useMaterial3: true,
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'drawer_rail example',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: HomePage(
        isDark: _mode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

/// A page with the drawer on the left and a content area that changes with the
/// selected entry.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // On a phone the drawer starts as the rail: its panel opens over the page.
  var _controller = DrawerRailController(
    selectedId: 'dashboard',
    collapsed: _phoneWidth,
  );

  static bool get _phoneWidth {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    return view.physicalSize.width / view.devicePixelRatio < 600;
  }

  String _title = 'Dashboard';

  /// Which version of the drawer's design to draw.
  DrawerRailDesign _design = DrawerRailDesign.v2;

  /// The button in the header that collapses the drawer.
  DrawerCollapseButton _collapseButton = DrawerCollapseButton.toggle;

  /// Toggles between the default left drawer and a fully custom right one.
  bool _customRight = false;

  /// Whether the pointer drives the drawer: hovering the rail expands it and
  /// hovering a group opens it, with no click needed.
  bool _hoverDriven = true;

  /// Whether leaving the drawer with the pointer also closes a drawer that was
  /// left expanded — the other half of "opens and closes by itself". Off at
  /// first: on, the panel hides whenever the pointer is out here on the
  /// switches, and what they change in it cannot be seen.
  bool _autoCollapse = false;

  /// Whether opening a group closes the one that was open.
  bool _accordion = false;

  bool _compact = false;
  bool _dynamicWidth = false;
  bool _wrapLabels = false;
  bool _flyoutTitles = false;
  bool _railOverflow = false;

  /// Whether SAP's shell bar runs across the top, taking over the drawer's
  /// collapse button and logo.
  bool _shellBar = false;

  /// How the drawer collapses and expands: presets of
  /// `DrawerRailTheme.animationDuration` and `animationCurve`, or `null` for
  /// the design's own. "Slow" shows v1 and v2 apart best. No overshooting
  /// curve (`easeOutBack`, `elasticOut`): the drawer clamps its motion to
  /// [0, 1], so they give no bounce.
  static const _motions = <String, (Duration, Curve)>{
    'Snappy': (Duration(milliseconds: 150), Curves.easeOutQuart),
    'Slow': (Duration(milliseconds: 700), Curves.easeInOutCubic),
    'Emphasized': (
      Duration(milliseconds: 500),
      Curves.easeInOutCubicEmphasized,
    ),
    'Bouncy': (Duration(milliseconds: 700), Curves.bounceOut),
    'None': (Duration.zero, Curves.linear),
  };
  String? _motion;

  /// Swaps in a new controller, keeping what is collapsed, selected and open.
  /// `accordion` is fixed at construction; and a mode picked from the mode
  /// menu overrides the hover switches until it is dropped.
  void _newController({bool? accordion, bool keepMode = true}) {
    final old = _controller;
    setState(() {
      _accordion = accordion ?? _accordion;
      _controller = DrawerRailController(
        accordion: _accordion,
        collapsed: old.collapsed,
        mode: keepMode ? old.mode : null,
        selectedId: old.selectedId,
        initiallyExpanded: old.expandedGroups,
      );
    });
    // After the drawer has moved its listener to the new one.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Simulate navigation by just updating the content area title.
  void _go(String title) => setState(() => _title = title);

  /// A fully customized theme placing the drawer on the right: an inverted,
  /// black drawer, wider layout, custom chrome icons and sentence-case
  /// sections.
  static const _rightTheme = DrawerRailTheme(
    position: DrawerRailPosition.right,
    expandedWidth: 320,
    railWidth: 84,
    borderRadius: 32,
    itemBorderRadius: 12,
    railItemHeight: 48,
    iconSize: 22,
    railIconSize: 24,
    pressedScale: 0.95,
    // Use a flat background highlight on hover instead of the default shadow.
    hoverEffect: DrawerHoverEffect.highlight,
    hoverHighlightColor: Color(0x1FFFFFFF),
    // Snappier hover feedback than the 160ms default.
    hoverAnimationDuration: Duration(milliseconds: 120),
    sectionUppercase: false,
    backgroundColor: Color(0xFF0A0A0A),
    selectedColor: Colors.white,
    onSelectedColor: Colors.black,
    iconColor: Colors.white,
    labelColor: Colors.white,
    sectionColor: Color(0xB3FFFFFF),
    mutedColor: Color(0x99FFFFFF),
    dividerColor: Color(0x33FFFFFF),
    menuBackgroundColor: Color(0xFF1C1C1C),
    searchFillColor: Color(0xFF1C1C1C),
    badgeTextColor: Color(0xFF2A2A2A),
    badgeCountColor: Colors.white,
    indicatorColor: Colors.white,
    sectionTextStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
    labelTextStyle: TextStyle(fontWeight: FontWeight.w600),
    // On a right-side drawer, flip the chevrons to point toward the edge.
    collapseIcon: Icons.chevron_right_rounded,
    expandIcon: Icons.chevron_left_rounded,
    groupTrailingIcon: Icons.expand_more_rounded,
    groupAnimationDuration: Duration(milliseconds: 260),
    // A little overshoot as a group unfolds, instead of the default ease-out.
    groupAnimationCurve: Curves.easeOutBack,
  );

  /// The look and behavior picked in the panel, layered one over the other.
  ///
  /// `version` sets a design with its own sizes and colors; `compact` shrinks
  /// whatever it is given; the switches below turn single options on; and
  /// `hoverAdaptive` is the one-line way to make the drawer pointer-driven —
  /// it switches the rail to hover and leaves links on click, since
  /// navigating because the pointer paused somewhere is hostile. Groups stay
  /// on click by default too; this demo opts them into hover so sweeping from
  /// one group to the next is something you can try.
  DrawerRailTheme get _theme {
    var theme = DrawerRailTheme.version(
      _design,
      base: _customRight ? _rightTheme : const DrawerRailTheme(),
      brightness:
          widget.isDark || _customRight ? Brightness.dark : Brightness.light,
      // SAP's cozy density on a touch screen: rows a finger can hit.
      cozy: switch (Theme.of(context).platform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        _ => false,
      },
    );
    // Horizon marks the selected item with a bar in indicatorColor: on the
    // custom theme's white pill the white bar vanished, so give it a tint.
    if (_customRight && _design == DrawerRailDesign.v3) {
      theme = theme.copyWith(
        selectedColor: const Color(0x33FFFFFF),
        onSelectedColor: Colors.white,
      );
    }
    if (_compact) theme = DrawerRailTheme.compact(base: theme);
    final motion = _motions[_motion];
    if (motion != null) {
      theme = theme.copyWith(
        animationDuration: motion.$1,
        animationCurve: motion.$2,
      );
    }
    // Under the shell bar the drawer's top corner meets the bar: square it.
    if (_shellBar) theme = theme.copyWith(borderRadius: 0);
    theme = theme.copyWith(
      dynamicWidth: _dynamicWidth,
      wrapLabels: _wrapLabels,
      flyoutHeader: _flyoutTitles,
      railOverflow:
          _railOverflow ? DrawerRailOverflow.menu : DrawerRailOverflow.scroll,
    );
    if (!_hoverDriven) return theme;
    return DrawerRailTheme.hoverAdaptive(
      base: theme,
      autoCollapse: _autoCollapse,
      groupTrigger: DrawerActivationMode.hover,
    );
  }

  DrawerLink _page(String id, String label, {IconData? icon}) => DrawerLink(
        id: id,
        icon: icon,
        label: label,
        onTap: (_) => _go(label),
      );

  List<DrawerEntry> get _entries => [
        const DrawerSection('Main'),
        DrawerLink(
          id: 'dashboard',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          label: 'Dashboard',
          onTap: (_) => _go('Dashboard'),
        ),
        DrawerLink(
          id: 'analytics',
          icon: Icons.bar_chart_rounded,
          label: 'Analytics',
          badge: const DrawerBadge.text('New'),
          onTap: (_) => _go('Analytics'),
        ),
        DrawerLink(
          id: 'notifications',
          icon: Icons.notifications_outlined,
          label: 'Notifications',
          onTap: (_) => _go('Notifications'),
        ),
        DrawerLink(
          id: 'payments',
          icon: Icons.account_balance_wallet_outlined,
          label: 'Payments',
          badge: const DrawerBadge.count(4),
          onTap: (_) => _go('Payments'),
        ),
        const DrawerSection('Workspace'),
        DrawerGroup(
          id: 'services',
          icon: Icons.apps_rounded,
          label: 'Services',
          children: [
            _page('it_consulting', 'IT Consulting',
                icon: Icons.computer_rounded),
            // Long enough to show what "Wrap labels" does; but the panel is
            // never narrower than its widest label, so short for "Dynamic
            // width".
            _page(
              'cloud',
              _dynamicWidth
                  ? 'Cloud Solutions'
                  : 'Cloud solutions and managed hosting',
              icon: Icons.cloud_outlined,
            ),
            _page('mobile', 'Mobile Apps', icon: Icons.phone_android_rounded),
          ],
        ),
        // A second group, so hovering straight from one to the next is
        // something you can actually try: the first closes as the second opens,
        // and in the rail the flyouts swap instead of stacking up.
        DrawerGroup(
          id: 'reports',
          icon: Icons.insert_chart_outlined_rounded,
          // Shown while Sales or Traffic is selected, so the group tells you
          // where you are even when it is closed.
          selectedIcon: Icons.insert_chart_rounded,
          label: 'Reports',
          badge: const DrawerBadge.text('New'),
          children: [
            _page('sales', 'Sales', icon: Icons.attach_money_rounded),
            _page('traffic', 'Traffic', icon: Icons.trending_up_rounded),
          ],
        ),
        // A group that is a page of its own: its label opens the overview,
        // its chevron opens the group. Three levels deep, with text-only
        // children, the way SAP's side navigation nests them.
        DrawerGroup(
          id: 'sales_area',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront_rounded,
          label: 'Sales area',
          onTap: (_) => _go('Sales area'),
          children: [
            _page('leads', 'Leads'),
            _page('quotes', 'Quotes'),
            DrawerGroup(
              id: 'orders',
              label: 'Orders',
              children: [
                _page('open_orders', 'Open orders'),
                _page('returns', 'Returns'),
              ],
            ),
          ],
        ),
      ];

  /// Pinned below the scrolling menu, like SAP's fixed items.
  List<DrawerEntry> get _footerEntries => [
        DrawerLink(
          id: 'create',
          icon: Icons.add_rounded,
          label: 'Quick create',
          emphasized: true,
          onTap: (_) => _go('Quick create'),
        ),
        DrawerLink(
          id: 'settings',
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings_rounded,
          label: 'Settings',
          onTap: (_) => _go('Settings'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = _theme;
    final phone = MediaQuery.sizeOf(context).width < 600;

    final drawer = DrawerRail(
      controller: _controller,
      entries: _entries,
      footerEntries: _footerEntries,
      theme: theme,
      // With the shell bar, its menu button and logo take over these.
      collapseButton: _shellBar ? DrawerCollapseButton.none : _collapseButton,
      headerBuilder: _shellBar
          ? null
          : (context, collapsed) {
              final logo = CircleAvatar(
                radius: 20,
                backgroundColor: _customRight ? Colors.white : scheme.primary,
                child: Text(
                  'DR',
                  style: TextStyle(
                    color: _customRight ? Colors.black : scheme.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              );
              if (collapsed) return logo;
              return Row(
                children: [
                  logo,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'drawer_rail',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: _customRight ? Colors.white : null,
                      ),
                    ),
                  ),
                ],
              );
            },
      footerBuilder: (context, collapsed) {
        final fg = _customRight ? Colors.white : scheme.onSurfaceVariant;
        if (collapsed) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: IconButton(
              tooltip: 'Dark mode',
              color: fg,
              icon: Icon(
                widget.isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
              ),
              onPressed: widget.onToggleTheme,
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(
                widget.isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                size: 20,
                color: fg,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Dark mode',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _customRight ? Colors.white : null,
                  ),
                ),
              ),
              Switch(
                value: widget.isDark,
                onChanged: (_) => widget.onToggleTheme(),
              ),
            ],
          ),
        );
      },
    );

    Widget toggle(
      String title,
      String subtitle,
      bool value,
      ValueChanged<bool>? onChanged,
    ) =>
        SwitchListTile(
          dense: true,
          value: value,
          onChanged: onChanged,
          title: Text(title),
          subtitle: Text(subtitle),
        );

    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                // Each design version is kept as it shipped: v1 is the
                // drawer up to 0.9, v2 the same look in fluid motion, v3
                // SAP's Horizon web side navigation.
                SegmentedButton<DrawerRailDesign>(
                  segments: const [
                    ButtonSegment(
                      value: DrawerRailDesign.v1,
                      label: Text('v1 classic'),
                    ),
                    ButtonSegment(
                      value: DrawerRailDesign.v2,
                      label: Text('v2 fluid'),
                    ),
                    ButtonSegment(
                      value: DrawerRailDesign.v3,
                      label: Text('v3 Horizon'),
                    ),
                  ],
                  selected: {_design},
                  onSelectionChanged: (s) => setState(() {
                    _design = s.single;
                    // Horizon has both; the switches show it, and turn them off.
                    if (_design == DrawerRailDesign.v3) {
                      _flyoutTitles = _railOverflow = true;
                    }
                  }),
                ),
                const SizedBox(height: 12),
                // How it collapses: try "Slow" with v1, then with v2.
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final name in [null, ..._motions.keys])
                      ChoiceChip(
                        label: Text(name ?? 'Default motion'),
                        selected: _motion == name,
                        onSelected: (_) => setState(() => _motion = name),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                // One button in the header, in each of its shapes.
                SegmentedButton<DrawerCollapseButton>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: DrawerCollapseButton.toggle,
                      label: Text('Toggle'),
                    ),
                    ButtonSegment(
                      value: DrawerCollapseButton.menu,
                      label: Text('Mode menu'),
                    ),
                    ButtonSegment(
                      value: DrawerCollapseButton.toggleWithContextMenu,
                      label: Text('Right-click'),
                    ),
                    ButtonSegment(
                      value: DrawerCollapseButton.toggleWithArrow,
                      label: Text('Arrow'),
                    ),
                  ],
                  selected: {_collapseButton},
                  onSelectionChanged: (s) =>
                      setState(() => _collapseButton = s.single),
                ),
                const SizedBox(height: 12),
                // Scale the button down if the content area is too narrow
                // (e.g. on a phone where the expanded drawer leaves little
                // room), so it never overflows.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: FilledButton.tonalIcon(
                    onPressed: () =>
                        setState(() => _customRight = !_customRight),
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: Text(
                      _customRight
                          ? 'Default drawer (left)'
                          : 'Custom drawer (right)',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Flip the behavior live, so the difference between click-
                // and hover-driven, or free and accordion groups, is
                // something you can feel rather than read about.
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      toggle(
                        'Open on hover',
                        'The rail expands and groups open when the pointer '
                            'rests on them. Clicking still works. A mode '
                            'picked from the mode menu takes over the rail.',
                        _hoverDriven,
                        (v) {
                          // The switch takes the rail back from a picked mode.
                          _hoverDriven = v;
                          _newController(keepMode: false);
                        },
                      ),
                      toggle(
                        'Close on exit',
                        'Leaving the drawer also collapses one you left '
                            'expanded, without rewriting the pinned state.',
                        _autoCollapse,
                        // Only meaningful while hover drives the drawer.
                        _hoverDriven
                            ? (v) {
                                _autoCollapse = v;
                                _newController(keepMode: false);
                              }
                            : null,
                      ),
                      toggle(
                        'Accordion groups',
                        'Opening a group closes the one that was open.',
                        _accordion,
                        (v) => _newController(accordion: v),
                      ),
                      toggle(
                        'Compact',
                        'Smaller rows, icons and rail.',
                        _compact,
                        (v) => setState(() => _compact = v),
                      ),
                      toggle(
                        'Dynamic width',
                        'The panel narrows to its widest entry. With hover '
                            'on, see it once the pointer is on the drawer.',
                        _dynamicWidth,
                        (v) => setState(() => _dynamicWidth = v),
                      ),
                      toggle(
                        'Wrap labels',
                        'A long label wraps instead of being cut short.',
                        _wrapLabels,
                        (v) => setState(() => _wrapLabels = v),
                      ),
                      toggle(
                        'Flyout titles',
                        "A group's flyout in the rail starts with its name. "
                            'Collapse the drawer to see it.',
                        _flyoutTitles,
                        (v) => setState(() => _flyoutTitles = v),
                      ),
                      toggle(
                        'Shell bar',
                        "SAP's top bar: the menu button and the logo move "
                            'up, with a search field and actions.',
                        _shellBar,
                        (v) => setState(() => _shellBar = v),
                      ),
                      toggle(
                        '"More" in the rail',
                        'Entries the rail has no room for move behind a '
                            '"more" button. Collapse the drawer and make the '
                            'window short (under ~700 px) to see it.',
                        _railOverflow,
                        (v) => setState(() => _railOverflow = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tip: the collapse button always wins — click it and the '
                  'drawer stays where you put it until you hover away again.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      // In place of an AppBar, not beside one: a single bar across the top.
      appBar: !_shellBar
          ? null
          : DrawerRailShellBar(
              controller: _controller,
              collapseButton: _collapseButton,
              theme: theme,
              logo: CircleAvatar(
                radius: 14,
                backgroundColor: _customRight ? Colors.white : scheme.primary,
                child: Text(
                  'DR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _customRight ? Colors.black : scheme.onPrimary,
                  ),
                ),
              ),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Flexible(child: Text('drawer_rail')),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Demo',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              search: const SizedBox(
                height: 36,
                child: TextField(
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Search',
                    suffixIcon: Icon(Icons.search_rounded, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(18)),
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () {},
                  icon: const Badge(
                    label: Text('10'),
                    child: Icon(Icons.notifications_none_rounded),
                  ),
                ),
                // On a phone, fewer actions leave the title its room.
                if (!phone)
                  IconButton(
                    tooltip: 'Help',
                    onPressed: () {},
                    icon: const Icon(Icons.help_outline_rounded),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: CircleAvatar(
                    radius: 14,
                    child: Icon(Icons.person_rounded, size: 18),
                  ),
                ),
                if (!phone)
                  IconButton(
                    tooltip: 'Apps',
                    onPressed: () {},
                    icon: const Icon(Icons.apps_rounded),
                  ),
              ],
            ),
      // Beside the page on a wide screen, over it on a phone.
      body: DrawerRailLayout(drawer: drawer, body: content),
    );
  }
}
