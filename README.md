<h1 align="center">
  <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/banner.png" alt="drawer_rail" width="860">
</h1>

<p align="center">
  <a href="https://pub.dev/packages/drawer_rail"><img src="https://img.shields.io/pub/v/drawer_rail.svg" alt="pub package"></a>
  <a href="https://pub.dev/packages/drawer_rail/score"><img src="https://img.shields.io/pub/points/drawer_rail?label=pub%20points&color=brightgreen" alt="pub points"></a>
  <a href="https://pub.dev/packages/drawer_rail/score"><img src="https://img.shields.io/pub/likes/drawer_rail" alt="likes"></a>
  <a href="https://github.com/Franklyn-R-Silva/drawer_rail/actions/workflows/ci.yaml"><img src="https://github.com/Franklyn-R-Silva/drawer_rail/actions/workflows/ci.yaml/badge.svg" alt="CI"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/Franklyn-R-Silva/drawer_rail"><img src="https://api.scorecard.dev/projects/github.com/Franklyn-R-Silva/drawer_rail/badge" alt="OpenSSF Scorecard"></a>
  <a href="https://www.bestpractices.dev/projects/17139"><img src="https://www.bestpractices.dev/projects/17139/badge" alt="OpenSSF Best Practices"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"></a>
</p>

**Flutter's `NavigationRail` and `NavigationDrawer` in one widget: a themeable
side navigation panel that collapses to an icon rail, with search, badges,
nested groups, flyouts, a mode menu and three designs to pick from, SAP
Horizon included.**

```sh
flutter pub add drawer_rail
```

### [▶ Try the live demo](https://franklyn-r-silva.github.io/drawer_rail/)

The [example app](example/lib/main.dart), running in your browser: collapse it
to the rail, hover it open, search, open a group as a flyout, switch between
the three designs and the collapse buttons, and try a fully custom right-side
theme.

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/hover.gif"
    alt="drawer_rail in a browser: the collapsed rail peeks open under the pointer, a group unfolds on hover, a link is picked, the drawer closes again when the pointer leaves, and dark mode is switched on from the footer"
    width="720"
  />
  <br />
  <sub>Pointer-driven, as in the live demo: the rail peeks open, a group unfolds
  under the pointer, and leaving closes it again. The pinned state never
  changes.</sub>
</p>

| Expanded panel | Search | Rail and flyout |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/panel.png" alt="The expanded panel: search field, section labels, text and count badges, an open group with the selected link, and a dark-mode footer" width="180" /> | <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/search.png" alt="Searching for repo: the panel shows only the matching links, flat, without sections or group headers" width="180" /> | <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/rail-flyout.png" alt="The collapsed icon rail with the Reports group open as a flyout menu beside it" width="107" /> |
| **Dark mode** | **Dark rail** | **Custom theme, on the right** |
| <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/panel-dark.png" alt="The expanded panel in dark mode, colored from the app ColorScheme" width="180" /> | <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/rail-dark.png" alt="The collapsed icon rail in dark mode" width="107" /> | <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/custom-right.png" alt="A fully custom theme: an inverted black drawer on the right, with sentence-case sections and a flat hover highlight" width="191" /> |
| **SAP Horizon (`v3`)** | **Horizon rail** | |
| <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/horizon.png" alt="The v3 SAP Horizon design: flat 32 px rows, the selected link marked by a pale blue tint and a blue bar on its leading edge, chevrons that point along the row while closed" width="169" /> | <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/horizon-rail.png" alt="The v3 SAP Horizon rail: square icon buttons, a small arrow beside each group, and the selected item marked by a blue bar" width="107" /> | |

`DrawerRail` has two states, both driven by your app's `ColorScheme`:

- an **expanded panel** — optional search, uppercase section labels, a selected
  pill, text/count badges and inline-expandable groups; and
- a narrow **icon rail** — where groups open as flyout menus.

State lives in a plain `ChangeNotifier` (`DrawerRailController`), so there is
**no dependency on any state-management package**.

## Features

- 🧩 Declarative content: `DrawerSection`, `DrawerLink`, `DrawerGroup`, with
  **nested groups** as deep as you need, groups that navigate, text-only items
  and `footerEntries` pinned below the menu.
- 🗂️ **Three designs, you pick:** `v1` (the classic drawer, the default), `v2`
  (the same look in fluid motion) and `v3` (SAP Fiori Horizon's web side
  navigation). Each stays as it shipped; new ones get a new number.
- ↔️ Animated collapse between a full panel and an icon rail.
- 🔘 **One collapse button with the mode menu** (expanded, collapsed, expand
  on hover), as a menu, a right-click/long press or a small arrow, or the
  classic chevron alone.
- 🧭 **An optional shell bar** across the top, after SAP's: the menu button,
  logo, title, search and actions, in place of your `AppBar`.
- 📱 **Responsive**: `DrawerRailLayout` opens the panel over the page on a
  phone instead of squeezing it, the shell bar folds its search into a button
  on narrow screens, and `v3` has SAP's cozy density for touch.
- 🖱️ **Opens and closes by itself on hover** (web/desktop), without ever
  overwriting the state you persist.
- 👆 **Correct cursors**: a hand over anything clickable, an arrow everywhere
  else — and it is themeable.
- 🔎 Built-in, diacritic-insensitive search (`"acao"` matches `"Ação"`) that
  also finds a whole group by its name.
- 🏷️ Text and count badges (`New`, `4`, `99+`).
- 🎨 Themeable via `DrawerRailTheme`, with automatic `ColorScheme` fallbacks.
- 🎞️ Every duration **and curve** exposed; honours the OS "reduce motion"
  setting automatically.
- 🌍 Localizable chrome via `DrawerRailLabels`.
- ⌨️ Keyboard-friendly: a rail button shows its label when it takes focus,
  Enter and Escape work in the search field, and the drawer stays out of an
  app-wide `SelectionArea`.
- 🦻 Screen readers hear each item as a button, which one is current, and
  whether a group is open.
- 🧱 Custom header and footer slots (avatar, dark-mode toggle, sign out, …).
- 📐 SAP's compact density, a panel that fits its widest label, labels that
  wrap, and a "more" button when the rail runs out of room.
- 🧪 No runtime dependencies beyond Flutter.

**Contents:** [Installation](#installation) · [Quick start](#quick-start) ·
[Entries](#entries) · [Search](#search) ·
[Design versions](#design-versions-v1-v2-v3) ·
[Collapse button & modes](#collapse-button--modes) ·
[Shell bar](#shell-bar-optional-top-bar) ·
[Phones](#phones-and-narrow-screens) ·
[The controller](#the-controller) · [Theming](#theming--fully-customizable) ·
[Hover](#opening-and-closing-on-hover-web--desktop) · [Cursors](#cursors) ·
[Header & footer](#header--footer) · [Localization](#localization) ·
[FAQ](#faq)

## drawer_rail or Flutter's own widgets?

Flutter ships [`NavigationRail`](https://api.flutter.dev/flutter/material/NavigationRail-class.html)
and [`NavigationDrawer`](https://api.flutter.dev/flutter/material/NavigationDrawer-class.html),
with no extra dependency. Reach for drawer_rail when you need what they leave
to you:

| You need | Use |
| -------- | --- |
| A narrow strip of destinations, optionally `extended` to show labels | `NavigationRail` |
| A modal drawer that slides over the screen (`Scaffold.drawer`), common on phones | `NavigationDrawer` |
| **One** widget that is a full panel *and* collapses to an icon rail, with search, sections, nested groups (flyouts in the rail), badges, hover-to-open and a SAP Horizon look | `drawer_rail` |

Flutter's two select a destination by `selectedIndex`; drawer_rail selects by
a string `id`, which is easier to map from a route. drawer_rail is not meant
for the `Scaffold.drawer` slot — see the note under [Quick start](#quick-start).

## Installation

Add it to your `pubspec.yaml`:

```yaml
dependencies:
  drawer_rail: ^0.10.0
```

Or let pub add it for you:

```bash
flutter pub add drawer_rail
```

Requires Flutter `>=3.32.0`. Works on every Flutter target;
the hover behavior needs a pointer, so it simply never fires on touch.

Then import it:

```dart
import 'package:drawer_rail/drawer_rail.dart';
```

## Quick start

Keep a `DrawerRailController` in your `State`, pass it and a list of entries to
`DrawerRail`, and place the drawer in a `Row` beside your content:

```dart
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = DrawerRailController(selectedId: 'dashboard');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          DrawerRail(
            controller: _controller,
            entries: [
              const DrawerSection('Main'),
              DrawerLink(
                id: 'dashboard',
                icon: Icons.dashboard_outlined,
                label: 'Dashboard',
                onTap: (context) => _open(context, const DashboardPage()),
              ),
              DrawerLink(
                id: 'payments',
                icon: Icons.account_balance_wallet_outlined,
                label: 'Payments',
                badge: const DrawerBadge.count(4),
                onTap: (context) => _open(context, const PaymentsPage()),
              ),
              const DrawerSection('Workspace'),
              DrawerGroup(
                id: 'services',
                icon: Icons.apps_rounded,
                label: 'Services',
                children: [
                  DrawerLink(
                    id: 'cloud',
                    icon: Icons.cloud_outlined,
                    label: 'Cloud Solutions',
                    onTap: (context) => _open(context, const CloudPage()),
                  ),
                ],
              ),
            ],
          ),
          const Expanded(child: Center(child: Text('Content'))),
        ],
      ),
    );
  }
}
```

> `DrawerRail` renders at a fixed width and animates it. Place it in a `Row`
> (or any layout that gives it an unbounded cross axis), **not** in the
> `Scaffold.drawer` slot. For phones, use
> [`DrawerRailLayout`](#phones-and-narrow-screens) instead of the `Row`.

## Phones and narrow screens

In a `Row`, a 300 px panel on a 390 px phone leaves the page a sliver.
`DrawerRailLayout` takes the drawer and the page and lays them out by width:
from 600 px up it is the same `Row`; narrower, the rail keeps its place beside
the page, and the expanded panel opens **over** it with a scrim, as a modal
drawer does. A tap on the scrim, or Escape while the focus is in the drawer,
collapses it again; while it is open, Tab cannot reach the page beneath.

```dart
Scaffold(
  body: DrawerRailLayout(
    drawer: DrawerRail(controller: _controller, entries: _entries),
    body: const Content(),
  ),
);
```

| On a phone, the rail beside the page | The panel opens over the page |
| :---: | :---: |
| <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/phone-rail.png" alt="A 390 px phone: the shell bar with the menu button over the rail, the logo, the title and two actions; the icon rail beside the page, which keeps the rest of the width" width="240" /> | <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/phone-panel.png" alt="The same phone with the panel open over the page, a scrim dimming the page behind it" width="240" /> |

Start the controller collapsed on a phone, so the page shows first, and tune
the breakpoint with `overlayBelowWidth` (or `0` to never overlay) and the
scrim with `scrimColor`. A hover peek opens over the page without the scrim:
it closes by itself.

For touch screens, `DrawerRailTheme.version(DrawerRailDesign.v3, cozy: true)`
gives Horizon's cozy density — 44 px rows and rail buttons instead of the
32 px measured for a mouse. `v1` and `v2` are 44 px already.

## Entries

| Type            | Purpose                                                        |
| --------------- | ------------------------------------------------------------- |
| `DrawerSection` | A non-interactive header; a divider in the collapsed rail.    |
| `DrawerLink`    | A tappable destination with `id`, `label`, `onTap` and an optional `icon`. |
| `DrawerGroup`   | Links and further groups; expands inline, or opens a flyout collapsed. With `onTap`, a destination too. |

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/flyout.gif"
    alt="The collapsed rail: clicking a group's icon opens its links as a flyout beside the rail; picking one selects it, and the group's rail button stays highlighted"
    width="560"
  />
</p>

`DrawerLink.onTap` receives the drawer's `BuildContext`, so you can navigate
from it directly. Set `danger: true` for destructive items (e.g. sign out) to
tint them with the error color, and `enabled: false` for one the user cannot
open yet: it stays visible, muted, and ignores taps, hover and the keyboard.

Every `id` must be unique across the whole list, group children included; a
debug build throws if two match.

Give a link a `selectedIcon` — typically the filled variant of an outlined
icon — and it swaps in while the link is selected. A `DrawerGroup`'s
`selectedIcon` shows while one of its children is selected, so a closed group
still tells you where you are. No need to rebuild the entries to swap icons.

### Nested groups, and groups that navigate

A group's `children` take links *and* groups, as deep as your menu goes. In
the panel each level unfolds inline, one indent further in; in the rail, a
nested group is a submenu of the flyout. Search reaches every level.

```dart
DrawerGroup(
  id: 'sales_area',
  icon: Icons.storefront_outlined,
  label: 'Sales area',
  onTap: (context) => _open(context, const SalesPage()), // optional
  children: [
    DrawerLink(id: 'leads', label: 'Leads', onTap: _openLeads),
    DrawerGroup(
      id: 'orders',
      label: 'Orders',
      children: [
        DrawerLink(id: 'open_orders', label: 'Open orders', onTap: _openOrders),
        DrawerLink(id: 'returns', label: 'Returns', onTap: _openReturns),
      ],
    ),
  ],
)
```

Give a group an `onTap` and it becomes a destination as well: its label opens
it and selects it, and only its chevron expands it. In the rail its flyout
starts with a header that does the same. With `accordion: true`, opening a
nested group keeps the groups around it open.

`icon` is optional on links and groups; in the rail, an item without one shows
its first letter.

### Footer entries and actions

`footerEntries` are pinned below the scrolling menu and above the
`footerBuilder`, set apart by a divider and collapsed like the rest — settings,
help, a "create" action. `emphasized: true` draws a link as an outlined action
in `DrawerRailTheme.indicatorColor`, like SAP's Quick Create:

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  footerEntries: [
    DrawerLink(
      id: 'create',
      icon: Icons.add_rounded,
      label: 'Quick create',
      emphasized: true,
      onTap: _create,
    ),
    DrawerLink(
      id: 'settings',
      icon: Icons.settings_outlined,
      label: 'Settings',
      onTap: _openSettings,
    ),
  ],
);
```

Their ids share the uniqueness rule with `entries`, and search finds them too.

### Badges

```dart
DrawerBadge.text('New');  // pill with text
DrawerBadge.count(4);     // numeric; hidden at 0, shown as "99+" above 99
```

## Search

Set `showSearch: true` (the default) and the panel gets a filter field; the
collapsed rail gets a magnifier that opens the panel **for the search only**
and focuses the field. It does not pin anything: picking a result, or tapping
anywhere outside the drawer, puts back the rail the user chose, and
`controller.collapsed` — the value you persist — never changes.

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/search.gif"
    alt="Searching from the rail: the magnifier opens the panel with the field focused, cloud and then repo filter the links, and Enter opens the first result and puts the rail back"
    width="560"
  />
</p>

- **Diacritics are ignored both ways**, so `acao` finds `Ação` and `lodz`
  finds `Łódź`. Letters that stand for two (`ß`, `æ`, `œ`) are not folded.
- **Spaces around the query are ignored**, like the one a phone keyboard adds
  after a suggestion.
- **Enter opens the first result that is not disabled; Escape clears the
  field**, and on an empty field ends a search the rail's button opened.
- **Group names match too.** Typing `repo` surfaces every link inside
  `Reports`, not just the children whose own label happens to carry the word.
- Results are shown **flat** — sections and group headers drop away, because a
  hierarchy no longer tells you anything once you are filtering.
- **Pinning the drawer collapsed clears the query.** The field is not on screen
  in the rail, so a query left running there would silently filter the panel the
  next time it opened. A hover peek or auto-hide is transient and deliberately
  leaves what you typed alone.
- **Hover never closes the panel while the field has focus.** Moving the
  pointer off the drawer mid-word no longer pulls the field out from under the
  keystrokes; the close waits until the field lets go of focus.

`showSearch: false` removes the field and the rail button alike.

## Design versions (v1, v2, v3)

The drawer's look is versioned. Each design is kept exactly as it shipped, so
an app picks one and keeps it until it chooses to move on; a new design gets
the next number rather than changing one you already use.

| Design | What you get |
| ------ | ------------ |
| `DrawerRailDesign.v1` (default) | The drawer as it was up to 0.9: panel and rail swap at once while the width slides. |
| `DrawerRailDesign.v2` | The same look in fluid motion: items narrow into rail buttons, labels fade without being squeezed into an ellipsis, captions thin to dividers, the header and footer ease to their new height, flyouts slide out of the rail. |
| `DrawerRailDesign.v3` | SAP Fiori Horizon's web side navigation, measured from SAP's own component: flat, 32 px rows, the selected item marked by a tint and a bar on its leading edge, a chevron that points along the row while closed, an arrow beside each group in the rail. |

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/versions.gif"
    alt="The three designs collapsing in turn: v1 swaps the panel for the rail at once, v2 eases the panel into the rail's shape, and v3 shows the flat SAP Horizon panel and rail"
    width="480"
  />
</p>

`DrawerRailTheme.version` gives a design its sizes and colors as well; `base`
keeps whatever else you set:

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  theme: DrawerRailTheme.version(
    DrawerRailDesign.v3,
    brightness: Theme.of(context).brightness,
  ),
);
```

`v1` and `v2` only set `design`. `v3` sets Horizon's measured values: a 256 px
panel and 64 px rail, 32 px rows, 16 px icons, the `#EBF8FF` tint with a
`#0064D9` bar, flyouts with a header, a "more" button for an overflowing rail
and a 300 ms width transition. Its colors are Horizon's light theme; with
`brightness: Brightness.dark` they are left to your `ColorScheme` and only the
shapes and motion apply. To keep your own sizes, set the field alone:
`DrawerRailTheme(design: DrawerRailDesign.v2)`.

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/wide-horizon.png"
    alt="The example app with the v3 SAP Horizon design: a flat white side navigation beside the content, the selected link tinted pale blue with a blue bar on its leading edge"
    width="720"
  />
</p>

## Collapse button & modes

`collapseButton:` picks the button in the header that collapses the drawer.
Besides the classic chevron, four variants offer the **mode menu** —
*Expanded*, *Collapsed*, *Expand on hover* — so one button does the job of
two:

| `collapseButton:` | What the user gets |
| ----------------- | ------------------ |
| `DrawerCollapseButton.toggle` (default) | The chevron: panel ↔ rail. |
| `DrawerCollapseButton.menu` | One button that opens the mode menu, with the current mode checked. |
| `DrawerCollapseButton.toggleWithContextMenu` | The chevron; a right-click, a long press, Shift+F10 or the context-menu key open the mode menu. |
| `DrawerCollapseButton.toggleWithArrow` | The chevron, with a small arrow in its corner (shown on hover or focus) that opens the mode menu; a long press opens it too. |
| `DrawerCollapseButton.none` | No button: collapse it yourself through the controller. |

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/modes.gif"
    alt="The mode menu: the button opens Expanded, Collapsed and Expand on hover; picking Collapsed pins the rail, Expand on hover makes the rail open under the pointer, and Expanded pins the panel again"
    width="480"
  />
</p>

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  collapseButton: DrawerCollapseButton.menu,
);
```

The chosen mode lands in `controller.mode` — the value to persist — and
`DrawerRailController(mode: ...)` restores it (see
[Persisting state](#persisting-state)). Once a mode is set, it is what decides
whether the rail opens on hover, and `DrawerRailTheme.railTrigger` no longer
does. `showCollapseButton: false` still works, and is deprecated in favor of
`DrawerCollapseButton.none`.

## Shell bar (optional top bar)

SAP's web apps put a bar across the top of the screen: a menu button that
collapses the side navigation, the logo and the product's name, then a search
field and the actions — notifications, help, the user, an app switcher.
`DrawerRailShellBar` is that bar. It is a `PreferredSizeWidget`, so it goes in
`Scaffold.appBar` **instead of** an `AppBar` — one bar, not two — and the
drawer sits in a `Row` below it:

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/shell-bar.png"
    alt="The shell bar across the top of the example app: a menu button over the rail, the logo, the title with a Demo tag, a search field, a notifications bell with a count, help, the user's avatar and an app switcher; the v3 SAP Horizon drawer below it, with a square corner"
    width="720"
  />
</p>

```dart
Scaffold(
  appBar: DrawerRailShellBar(
    controller: _controller,
    theme: _drawerTheme, // the drawer's, so the two share their colors
    logo: Image.asset('assets/logo.png', height: 28),
    title: const Text('My app'),
    search: const TextField(
      decoration: InputDecoration(isDense: true, hintText: 'Search'),
    ),
    actions: [
      IconButton(
        tooltip: 'Notifications',
        icon: const Badge(label: Text('10'), child: Icon(Icons.notifications_none)),
        onPressed: _openNotifications,
      ),
      const CircleAvatar(radius: 14),
    ],
  ),
  body: Row(
    children: [
      DrawerRail(
        controller: _controller,
        theme: _drawerTheme,
        entries: _entries,
        collapseButton: DrawerCollapseButton.none, // the bar's button does it
      ),
      const Expanded(child: Content()),
    ],
  ),
);
```

- **One collapse button.** The bar's menu button collapses and expands the
  drawer, so give the drawer `collapseButton: DrawerCollapseButton.none`, and
  move the logo out of its `headerBuilder` into the bar's `logo`. The menu
  button takes the same shapes as the drawer's: `collapseButton:
  DrawerCollapseButton.menu` (or `.toggleWithContextMenu`, `.toggleWithArrow`)
  offers the mode menu from the bar.
- **Everything is a slot.** `logo`, `title` (a `Text`, or a row with a "Trial"
  tag beside it), `search` (any widget, up to `searchMaxWidth`, 400 by
  default) and `actions` are yours to fill. Leave `controller` out for a bar
  without a menu button.
- **Colors follow the drawer.** The background is the drawer's
  `backgroundColor`, the title and icons its `labelColor` — a navy rail gets a
  navy bar. Override them with `backgroundColor` and `foregroundColor`; set
  `height` (52 by default, SAP's), `padding`, or `shadow: []` for a flat bar.
- **It adapts to its width.** The menu button is centered in a slot as wide as
  the rail, so it sits right over the rail's icons. The gutters grow from 4 px
  on a phone to 8 on a tablet and 16 on a desktop (`padding` overrides them).
  Below `searchCollapseWidth` (600 by default) the search field folds into a
  search button that opens it across the bar, with a back button and Escape
  to close it, so the title keeps its room.
- **Only where you want it.** It is optional and separate from the drawer: show
  it on wide screens and keep your own `AppBar` on a phone, say, by picking
  one or the other from `MediaQuery.sizeOf(context).width`.

Under the bar, square the drawer's corner with `borderRadius: 0`; `v3` already
does. With no header left in the drawer, `v2` and `v3` keep a little air above
its search so it does not touch the bar; `v1` stays flush, as in 0.9.

## The controller

`DrawerRailController` is a `ChangeNotifier`:

```dart
final controller = DrawerRailController(
  collapsed: false,
  selectedId: 'dashboard',
  initiallyExpanded: {'services'},
  accordion: true, // opening a group closes the open one (default: false)
);

controller.toggleCollapsed();   // panel <-> rail
controller.setCollapsed(true);
controller.select('payments');  // highlight an entry
controller.clearSelection();
controller.toggleGroup('services');
controller.setGroupExpanded('services', true); // idempotent
controller.toggleGroup('orders', ancestors: ['sales_area']); // accordion keeps them open
controller.setMode(DrawerRailMode.expandOnHover); // what the mode menu calls
controller.setHoverHold(true);  // keep a hover-opened drawer open for now
controller.resetHoverState();   // drop a peek/auto-hide, keep `collapsed`
```

`DrawerRail` calls `resetHoverState()` for you when it leaves the tree, so a
controller that outlives the drawer — one hoisted above the navigator, say —
never goes on reporting a peek that nothing is holding open. Calling it on an
already-disposed controller is a no-op, so teardown order stays yours.

Reading state — the distinction matters once hover is involved:

| Getter | Meaning |
| ------ | ------- |
| `collapsed` | The **pinned** state. This is the one to persist; hover never writes it. |
| `mode` | The mode picked from the mode menu (`expanded`, `collapsed`, `expandOnHover`), or `null` until one is set. Persist it instead of `collapsed` when the drawer offers the menu. |
| `railCollapsed` | What is **on screen right now**. Use it for layout that must line up with the drawer's real width. |
| `hoverPeeking` | A collapsed rail is currently held open by the pointer. Transient. |
| `hoverHidden` | An expanded panel is currently held shut by the pointer having left. Transient. |
| `hoverHeld` | The app is holding the drawer open against hover — see [Keeping it open for your own overlays](#keeping-it-open-for-your-own-overlays). Transient. |

### Selection that follows the route

By default, tapping a link selects it and then runs its `onTap`. If your app
derives the selection from the current route instead, turn that off and call
`select` as the location changes:

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  selectOnTap: false, // the router decides what is selected
);

// wherever you observe the route:
_controller.select(idForLocation(location));
```

Selecting on tap fights a route-driven selection: a link that *pushes* a route
marks itself in the menu of the screen underneath, which stays mounted below
the new one and still shows the wrong item once the user comes back.

### Persisting state

The controller does not persist anything itself. To remember, say, the collapse
state, listen and save it wherever you like:

```dart
controller.addListener(() {
  prefs.setBool('drawer_collapsed', controller.collapsed);
});
```

With the mode menu, save the mode instead and hand it back on the next start:

```dart
final saved = prefs.getString('drawer_mode');
final controller = DrawerRailController(
  mode: DrawerRailMode.values.asNameMap()[saved], // null: no mode yet
);
controller.addListener(() {
  final mode = controller.mode;
  if (mode != null) prefs.setString('drawer_mode', mode.name);
});
```

## Theming — fully customizable

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/theme.gif"
    alt="Theming live: a fully custom theme moves the drawer to the right as an inverted black panel, the pointer runs over its items, the default theme comes back, and the v3 SAP Horizon design is picked from the example's switch"
    width="560"
  />
</p>

Everything falls back to the ambient `ColorScheme`, so the drawer looks right
with zero configuration. When you want control, **every** size, spacing, color,
text style, icon and animation is exposed on `DrawerRailTheme` — override only
what you need:

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  theme: const DrawerRailTheme(
    // Design version (see "Design versions")
    design: DrawerRailDesign.v2,

    // Sizing & layout
    expandedWidth: 320,
    railWidth: 72,
    borderRadius: 28,
    itemBorderRadius: 12,
    iconSize: 22,
    railIconSize: 24,
    railItemHeight: 48,
    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    itemPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    groupChildIndent: 28,
    iconSpacing: 16,
    position: DrawerRailPosition.left, // or .right
    dynamicWidth: false,  // true: the panel narrows to its widest entry
    wrapLabels: false,    // true: long labels wrap instead of an ellipsis
    flyoutHeader: false,  // true: a rail flyout starts with its group's name
    railOverflow: DrawerRailOverflow.scroll, // or .menu: a "more" button

    // Colors
    selectedColor: Color(0xFF6366F1),
    onSelectedColor: Colors.white,
    iconColor: Color(0xFF334155),
    labelColor: Color(0xFF0F172A),
    sectionColor: Color(0xFF6366F1),
    badgeCountColor: Color(0xFFEF4444),
    indicatorColor: Color(0xFF0064D9), // v3 selection bar, emphasized links

    // Hover feedback: shadow (default), highlight or none
    hoverEffect: DrawerHoverEffect.shadow,
    hoverShadowColor: Color(0x1F6366F1),    // used in shadow mode
    hoverHighlightColor: Color(0x146366F1), // used in highlight mode

    // Activation: click (default) or hover, for web/desktop
    railTrigger: DrawerActivationMode.hover,  // pointer peeks the rail open
    groupTrigger: DrawerActivationMode.hover, // pointer opens groups/flyouts
    linkTrigger: DrawerActivationMode.click,  // hover here also navigates
    railAutoCollapse: true,                   // leaving also closes it again
    hoverOpenDelay: Duration(milliseconds: 120),
    hoverCloseDelay: Duration(milliseconds: 220),
    hoverSelectDelay: Duration(milliseconds: 300),
    hoverAutoCollapseDelay: Duration(milliseconds: 450),

    // Cursors
    clickableCursor: SystemMouseCursors.click,
    inertCursor: SystemMouseCursors.basic,

    // Text styles (label color is applied automatically per state)
    labelTextStyle: TextStyle(fontWeight: FontWeight.w600),
    sectionTextStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
    badgeTextStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
    sectionUppercase: true,

    // Icons for the built-in chrome
    collapseIcon: Icons.chevron_left_rounded,
    expandIcon: Icons.chevron_right_rounded,
    searchIcon: Icons.search_rounded,
    clearSearchIcon: Icons.close_rounded,
    groupTrailingIcon: Icons.keyboard_arrow_down_rounded,
    modeIcon: Icons.view_sidebar_outlined,
    overflowIcon: Icons.more_horiz_rounded,

    // Animation
    animationDuration: Duration(milliseconds: 240),
    animationCurve: Curves.easeOutCubic,
    groupAnimationDuration: Duration(milliseconds: 200),
    groupAnimationCurve: Curves.easeOutCubic,
    hoverAnimationDuration: Duration(milliseconds: 160),
    hoverAnimationCurve: Curves.easeOut,
    pressedScale: 0.97,
    pressAnimationDuration: Duration(milliseconds: 140),
  ),
);
```

For a denser drawer, the way SAP's compact density does it,
`DrawerRailTheme.compact()` shrinks the rows, icons, paddings and rail, and
keeps everything else from its `base`:

```dart
DrawerRail(
  theme: DrawerRailTheme.compact(
    base: DrawerRailTheme.version(DrawerRailDesign.v2),
  ),
  // ...
);
```

Already have a theme and only want to change a few things? Use `copyWith`:

```dart
const brand = DrawerRailTheme(selectedColor: Color(0xFF6366F1));

DrawerRail(
  theme: brand.copyWith(railWidth: 88, position: DrawerRailPosition.right),
  // ...
);
```

### Set it once, in `ThemeData`

`DrawerRailTheme` is a `ThemeExtension`. Register it in `ThemeData.extensions`
and every `DrawerRail` without a `theme:` picks it up. Light and dark can
differ, and switching between them animates the drawer with the rest of the
app:

```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [DrawerRailTheme(hoverEffect: DrawerHoverEffect.highlight)],
  ),
  darkTheme: ThemeData.dark().copyWith(
    extensions: const [DrawerRailTheme(backgroundColor: Color(0xFF111318))],
  ),
  // DrawerRail(...) without a theme: picks the right one.
)
```

An explicit `theme:` on a `DrawerRail` still wins over the extension.

### What each field actually does

Every row says **what the option turns on and what visibly moves** when you
change it. Defaults in parentheses.

#### Sizing & layout

| Field | What it changes |
| ----- | --------------- |
| `expandedWidth` (`300`) | Width of the full panel. The drawer animates *to* this number when expanded. |
| `railWidth` (`76`) | Width of the icon rail. The collapse animation runs between these two numbers. |
| `railItemHeight` (`44`) | Height of each rail icon button — the rail's vertical density. |
| `iconSize` (`20`) / `railIconSize` (`22`) | Icon size in the panel / in the rail. They differ because rail icons carry the meaning alone. |
| `borderRadius` (`24`) | Rounds the drawer's **inner** edge only — the side facing your content. The outer edge stays square against the window. |
| `itemBorderRadius` (`14`) | Rounds each item's hover/selected background, the search field and flyout menus. |
| `contentPadding` | Padding around the scrolling list as a whole. |
| `itemPadding` | Padding *inside* each item — the main lever for row height in the panel. |
| `groupChildIndent` (`24`) | How far a group's children are indented from the start edge (the right one in a right-to-left app), so the hierarchy reads. |
| `headerPadding` (`16, 12, 8, 8`) / `railHeaderPadding` (`12` above and below) | Padding around the header in the panel / in the rail. |
| `searchPadding` (`16, 0, 16, 8`) | Padding around the search field. The field's own height comes from `searchDecoration`. |
| `footerMaxHeight` (none) | The tallest the footer may grow. Taller footer content scrolls inside that height instead of taking room from the menu. |
| `iconSpacing` (`16`) | The space between an item's icon and its label in the panel. |
| `dynamicWidth` (`false`) | The panel narrows to its widest entry, with `expandedWidth` as the most it may take. Entries inside closed groups count too, so opening a group never widens the drawer. |
| `wrapLabels` (`false`) | A label too long for its line wraps onto the next instead of ending in an ellipsis. |
| `flyoutHeader` (`false`) | A group's flyout in the rail starts with the group's name, in bold. A group with its own `onTap` always gets it, as a link. |
| `railOverflow` (`scroll`) | `menu` moves the entries the rail has no room for behind a "more" button at its bottom, opened as a flyout. |
| `position` (`left`) | Which side the drawer sits on. Flips which edge is rounded **and** which way the default shadow falls. It does **not** reorder your `Row` — do that yourself. |

#### Colors

| Field | What it changes |
| ----- | --------------- |
| `backgroundColor` (`surface`) | The drawer surface. Also used as the opaque backing behind a lifted item, so hover shadows read as elevation instead of haze. |
| `selectedColor` (`primary`) | Fill of the selected pill, and a text badge's dot in the rail. |
| `onSelectedColor` (`onPrimary`) | Icon and label color *on top of* the selected pill, and a text badge's dot on the selected rail item. |
| `iconColor` / `labelColor` (`onSurface`) | Unselected icon / label color — in the panel, the rail *and* the flyouts. Overridden by the error color on `danger: true` links. |
| `mutedColor` (`onSurfaceVariant`) | Secondary chrome: the collapse/expand and search buttons, the search field's icon, hint and clear button, group chevrons, the "no results" message. |
| `dividerColor` (ambient) | The divider above the footer and the section dividers in the rail. |
| `focusColor` (ambient) | The overlay on an item with keyboard focus — worth setting on a dark drawer in a light app, where the default is too faint to see. |
| `sectionColor` (`primary`) | Section header color. Ignored if `sectionTextStyle` already sets a color. |
| `badgeTextColor` / `badgeCountColor` | Background of a `DrawerBadge.text` pill / a `DrawerBadge.count` pill. The text on it is the scheme's matching "on" color by default, and black or white, whichever reads, on a color of your own. |
| `menuBackgroundColor` | Background of the flyout menu a group opens in the collapsed rail. |
| `searchFillColor` | Fill of the built-in search field. Ignored if you pass your own `searchDecoration`. |
| `indicatorColor` (`primary`) | The accent of the drawer's actions: the bar that marks the selected item in `v3`, and the label, icon and outline of an `emphasized` link. |
| `shadow` | The drawer's own drop shadow. Defaults to a soft shadow on the outer edge; pass `[]` for a flat look. |

#### Hover feedback (how an item reacts under the pointer)

| Field | What it changes |
| ----- | --------------- |
| `hoverEffect` (`shadow`) | `shadow` lifts the item on an opaque surface, `highlight` tints its background flat, `none` disables both. The press micro-scale still runs in all three. |
| `hoverShadowColor` | Color of the lift shadow. Only read in `shadow` mode. |
| `hoverHighlightColor` | The background tint. Only read in `highlight` mode. |
| `hoverAnimationDuration` (`160ms`) | How long that shadow/tint takes to fade **in and out**. Set to `Duration.zero` to snap. |
| `hoverAnimationCurve` (`easeOut`) | The curve of that fade. |
| `pressedScale` (`0.97`) | How far an item shrinks while held. It springs back with a slight overshoot on release. Set it to `1` to switch the micro-scale off. |
| `pressAnimationDuration` (`140ms`) | How long that shrink takes. |

#### Activation (what opens things — click or pointer)

| Field | What it turns on |
| ----- | ---------------- |
| `railTrigger` (`click`) | Set to `hover` and the collapsed rail **expands when the pointer enters it** and collapses again when it leaves. A temporary peek — it never writes `controller.collapsed`. |
| `groupTrigger` (`click`) | Set to `hover` and groups open under the pointer: inline in the panel, as a flyout in the rail. Flyouts open *beside* the rail, so the buttons below stay reachable, and only one is ever open at a time. |
| `linkTrigger` (`click`) | Set to `hover` and resting on a link **runs its `onTap`** — navigation included. See the warning below. |
| `railAutoCollapse` (`false`) | Only with `railTrigger: hover`. Also closes a drawer the user left **expanded** when the pointer leaves, making hover fully symmetric. Off by default because it takes away a panel someone deliberately pinned. |
| `hoverOpenDelay` (`120ms`) | How long the pointer must rest before a hover-open fires. Raise it if the drawer feels twitchy. |
| `hoverCloseDelay` (`220ms`) | Grace period after the pointer leaves. Long enough to cross the gap from a rail button to its flyout without the menu slamming shut. |
| `hoverSelectDelay` (`300ms`) | Dwell required before `linkTrigger: hover` navigates. Longer on purpose — the action is not undoable. |
| `hoverAutoCollapseDelay` (`450ms`) | Grace period before `railAutoCollapse` closes a pinned-open drawer. Longest of the four, because most is at stake. |

#### Cursors

| Field | What it changes |
| ----- | --------------- |
| `clickableCursor` (`click`) | The cursor over every link, group header, rail button and flyout item. |
| `inertCursor` (`basic`) | The cursor over the drawer's non-interactive chrome — background, section headers, dividers — and over disabled links. This is what makes the pointer **revert** when it leaves an item instead of dragging the hand cursor around. |

#### Text & icons

| Field | What it changes |
| ----- | --------------- |
| `labelTextStyle` / `selectedLabelTextStyle` | Item label style, unselected / selected. Colors are applied per state on top, so setting a color here is usually pointless. |
| `sectionTextStyle` | Section header style. Unlike the others, a color set here **is** respected. |
| `badgeTextStyle` | Badge label style. |
| `sectionUppercase` (`true`) | Uppercases section labels for display. Your string is untouched — search still matches the original. |
| `collapseIcon` / `expandIcon` | The chrome toggle in each state. Flip them for a right-side drawer, or they point the wrong way. |
| `searchIcon` / `clearSearchIcon` | Search field leading icon / the clear button that appears once you type. |
| `groupTrailingIcon` | The chevron on a group header. It rotates 180° when the group opens (in `v3`, a quarter turn from pointing along the row). Also the arrow of `DrawerCollapseButton.toggleWithArrow`. |
| `modeIcon` | The icon of `DrawerCollapseButton.menu`. |
| `overflowIcon` | The rail's "more" button, with `railOverflow: menu`. |

#### Motion

| Field | What it changes |
| ----- | --------------- |
| `animationDuration` (`240ms`) / `animationCurve` (`easeOutCubic`) | The panel ↔ rail width animation. |
| `groupAnimationDuration` (`200ms`) / `groupAnimationCurve` (`easeOutCubic`) | The group unfold **and** its chevron rotation. Try `Curves.easeOutBack` for a little overshoot. |
| `pressAnimationDuration` (`140ms`) | The press micro-scale. |
| `design` (`v1`) | How the collapse moves, as well as how the drawer looks — see [Design versions](#design-versions-v1-v2-v3). |

In `v1`, while the drawer animates its width, the content is laid out at the
width it is heading *to* and anchored against the edge that does not move —
the rail is revealed rather than squeezed, so nothing re-wraps, ellipsises or
slides sideways on the way. With `position: right` that anchor flips with it.
In `v2` and `v3` the panel instead eases into the rail's shape over the same
duration and curve: every item morphs from a row into a rail button, its label
fading out at full size rather than being squeezed.

> **Reduce motion is automatic.** When the OS asks for reduced animations
> (`MediaQuery.disableAnimations`), every duration above collapses to zero and
> `pressedScale` is forced to `1`, so the drawer snaps between states and items
> stop shrinking under the pointer — a scale is movement however short its
> duration. The hover *delays* are deliberately kept: they gate an interaction,
> not a motion effect, and zeroing them would make the drawer fire on the
> slightest twitch.

## Opening and closing on hover (web & desktop)

By default everything is driven by clicks. To make the drawer open and close by
itself under the mouse, use the preset:

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  theme: DrawerRailTheme.hoverAdaptive(),
);
```

That single line switches the rail to hover and turns on `railAutoCollapse`,
so:

| You do this | The drawer does this |
| ----------- | -------------------- |
| Move the pointer onto the rail | Expands to the full panel after `hoverOpenDelay` |
| Move the pointer away | Collapses back after `hoverCloseDelay` (or `hoverAutoCollapseDelay` if it was pinned open) |
| Click the collapse button | **Pins** that state — hover stops fighting you until you move away and back |
| Tap anything on a touch device | Works exactly as before; hover events never fire there |

Groups stay on click. The preset used to open them on hover too, and every app
built on it switched that back off: an inline group opening on the way to
another item pushes that item down and out from under the pointer. Ask for it
explicitly if you want it:

```dart
DrawerRailTheme.hoverAdaptive(groupTrigger: DrawerActivationMode.hover)
```

Layer it on top of your own styling with `base`, and turn the closing half off
if you only want hover to *open*:

```dart
DrawerRailTheme.hoverAdaptive(
  base: const DrawerRailTheme(hoverEffect: DrawerHoverEffect.highlight),
  autoCollapse: false,
  openDelay: const Duration(milliseconds: 80),
)
```

Or wire the three triggers by hand for full control:

```dart
const DrawerRailTheme(
  railTrigger: DrawerActivationMode.hover,   // rail expands while hovered
  groupTrigger: DrawerActivationMode.hover,  // groups & flyouts open on hover
  railAutoCollapse: true,                    // and closes again on exit
)
```

### Rules worth knowing

- **Hover never replaces the click.** Every item stays tappable in every mode,
  so touch users — where hover events simply never fire — are never locked out.
- **Hover never writes `controller.collapsed`.** A peek widens the drawer and an
  auto-collapse narrows it, both temporarily. The pinned state you persist stays
  untouched, so someone brushing past the drawer never rewrites their saved
  preference. Read `controller.railCollapsed` for the width actually on screen,
  and keep persisting `collapsed`.
- **An explicit click always wins.** Hitting collapse/expand cancels any hover
  timer in flight, so a pending peek cannot undo your click a frame later.
- **A group you opened by clicking stays open** when the pointer leaves — inline
  or as a rail flyout. Only what hover itself opened is closed again —
  including when the whole panel closes, so nothing is left hanging open for
  next time.
- **Clicking a group hover already opened pins it.** Hover opens a group in
  120ms, quicker than anyone clicks, so a click that toggled would shut nearly
  every group the user was reaching to open.
- **Sweeping down a list of groups leaves nothing behind.** Each group keeps its
  own timer, so moving straight from one to the next closes the first and opens
  the second; in the rail, only one flyout is ever open at a time.

### Keeping it open for your own overlays

A menu, popup or dialog opened from your header or footer is drawn *outside*
the drawer, so moving the pointer onto it reads as leaving — and hover would
collapse the panel from under it. Hold the drawer for as long as the overlay is
up:

```dart
MenuAnchor(
  onOpen: () => controller.setHoverHold(true),
  onClose: () => controller.setHoverHold(false),
  // ...
)
```

The close is put off, not dropped: once released, the drawer closes if the
pointer is still away, exactly as it would have. The header also keeps its
place in the widget tree across a collapse, so a menu open in it is no longer
torn down — no `GlobalKey` needed.

### The one to be careful with

`linkTrigger: DrawerActivationMode.hover` resting on a link for
`hoverSelectDelay` runs its `onTap`, navigation included. On a dense menu that
can move the user somewhere they only meant to pass over, and there is no
keyboard equivalent to undo it. The dwell delay makes it unlikely, not
impossible. `hoverAdaptive` deliberately leaves this on `click` — only turn it
on if pointer-driven navigation is genuinely what you want.

## Cursors

The pointer becomes a hand over anything clickable and reverts to an arrow over
the drawer's own chrome. That is on by default and needs no configuration, but
both halves are themeable:

```dart
const DrawerRailTheme(
  clickableCursor: SystemMouseCursors.click, // links, groups, rail buttons
  inertCursor: SystemMouseCursors.basic,     // background, sections, dividers
)
```

`AnimatedPressCard` is exported, so custom header/footer content can get the
same cursor and press behavior as the built-in items.

### Widget-level customization

Beyond the theme, `DrawerRail` itself exposes toggles and slots:

| Field | Purpose |
| ----- | ------- |
| `showSearch` | Show/hide the built-in search. |
| `collapseButton` | The collapse button and its mode menu — see [Collapse button & modes](#collapse-button--modes). Replaces the deprecated `showCollapseButton`. |
| `footerEntries` | Entries pinned below the scrolling menu — see [Footer entries and actions](#footer-entries-and-actions). |
| `showFooterDivider` | Draw a divider above the footer. |
| `headerBuilder` / `footerBuilder` | Fully custom header/footer per state. |
| `searchDecoration` | Replace the search field's `InputDecoration`. |
| `selectOnTap` | Whether tapping a link selects it (default `true`). Turn off when the route drives the selection. |
| `labels` | Localize every built-in string (see below). |

Full control of the search field:

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  searchDecoration: InputDecoration(
    hintText: 'Type to filter…',
    prefixIcon: const Icon(Icons.filter_list_rounded),
    filled: true,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
  ),
);
```

## Header & footer

Provide custom slots. Both builders receive the current `collapsed` state so
you can return a compact variant on the rail:

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  headerBuilder: (context, collapsed) =>
      collapsed ? const _Logo() : const _LogoWithName(),
  footerBuilder: (context, collapsed) => DarkModeToggle(collapsed: collapsed),
);
```

On short screens the header and footer eat into the menu. Tighten the chrome
around them and cap the footer from the theme:

```dart
DrawerRail(
  // ...
  theme: const DrawerRailTheme(
    headerPadding: EdgeInsets.fromLTRB(12, 8, 4, 4),
    railHeaderPadding: EdgeInsets.symmetric(vertical: 8),
    searchPadding: EdgeInsets.fromLTRB(12, 0, 12, 4),
    footerMaxHeight: 160, // taller footer content scrolls
  ),
);
```

## Localization

```dart
DrawerRail(
  controller: _controller,
  entries: _entries,
  labels: const DrawerRailLabels(
    searchHint: 'Buscar...',
    noResults: 'Nenhum resultado',
    expandTooltip: 'Expandir',
    collapseTooltip: 'Recolher',
    searchTooltip: 'Buscar',
    clearSearchTooltip: 'Limpar busca',
    modeTooltip: 'Menu lateral',          // the mode menu's button
    modeExpanded: 'Expandido',
    modeCollapsed: 'Recolhido',
    modeExpandOnHover: 'Expandir ao passar o mouse',
    moreTooltip: 'Mais',                  // the rail's "more" button
  ),
);
```

Wire it to your existing delegate by building the labels from whatever
`AppLocalizations` you already have, or override a single string with
`copyWith`:

```dart
labels: const DrawerRailLabels().copyWith(noResults: 'Nada encontrado'),
```

If the app already uses `flutter_localizations`, `DrawerRailLabels.fromMaterial`
takes the search, clear, expand/collapse and "more" strings from
`MaterialLocalizations`, in every language it ships. Material has no "no
results" string or names for the modes, so pass your own:

```dart
labels: DrawerRailLabels.fromMaterial(
  MaterialLocalizations.of(context),
  noResults: AppLocalizations.of(context).noResults,
),
```

`DrawerRailLabels` and `DrawerBadge` compare by value, so rebuilding them inline
costs nothing and they can be asserted on directly in tests.

## Example

Try it [in your browser](https://franklyn-r-silva.github.io/drawer_rail/), or
run it yourself. A complete, runnable example lives in
[`example/`](example/lib/main.dart), in black and white so the drawer's own
shapes stand out: a header logo, a dark-mode footer toggle, badges, nested
groups and a group that navigates, footer entries with an emphasized "Quick
create". Pick the design (**v1 classic**, **v2 fluid**, **v3 Horizon**) and the
collapse button live, and flip **Open on hover**, **Close on exit**,
**Accordion groups**, **Compact**, **Dynamic width**, **Wrap labels**,
**Flyout titles**, **Shell bar** and **"More" in the rail**, so you can feel each option
rather than guess at it. A button swaps to a fully custom right-side theme.

```bash
cd example
flutter run -d chrome   # hover behavior needs a pointer device
```

## FAQ

**Does it work on phones and tablets?** Yes. Every item stays tappable in every
mode; the hover behavior simply never fires without a pointer. Lay it out with
[`DrawerRailLayout`](#phones-and-narrow-screens) so the panel opens over the
page on a phone, and use `cozy: true` with `v3`.

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/drawer_rail/main/screenshots/drawer_rail.gif"
    alt="drawer_rail on an Android phone: tapping through the rail, a flyout, the expanded panel and a group"
    width="240"
  />
</p>

**Can it go in `Scaffold.drawer`?** No. It renders at a fixed width and animates
it, so place it in a `Row` beside your content. For a modal drawer on a phone,
use Flutter's `NavigationDrawer` there.

**My router decides what is selected.** Pass `selectOnTap: false` and call
`controller.select(id)` as the location changes — see
[Selection that follows the route](#selection-that-follows-the-route).

**How do I remember whether it was collapsed?** Listen to the controller and
save `controller.collapsed` — or `controller.mode` with the mode menu — see
[Persisting state](#persisting-state). Hover never writes either.

**Will updating change how my drawer looks?** No. The default design is `v1`,
the drawer as it was; everything new is opt-in. Move to `v2` or `v3` when you
choose to.

**Can it look like SAP Fiori?** Yes: `DrawerRailTheme.version(DrawerRailDesign.v3)`
gives you the Horizon web side navigation, `collapseButton:
DrawerCollapseButton.menu` its mode menu, and `DrawerRailShellBar` the bar
across the top. See [Design versions](#design-versions-v1-v2-v3) and
[Shell bar](#shell-bar-optional-top-bar).

**Will the shell bar give me two app bars?** No: it is the app bar. Put it in
`Scaffold.appBar` where your `AppBar` was.

**Can it sit on the right?** `DrawerRailTheme(position: DrawerRailPosition.right)`;
reorder your `Row` to match.

## Contributing

Contributions are welcome from everyone, and none has to be perfect. The
[contributing guide](CONTRIBUTING.md) gets you from clone to a running example
and a green test suite in five minutes; issues labelled
[`good first issue`](https://github.com/Franklyn-R-Silva/drawer_rail/labels/good%20first%20issue)
are a good place to start. Questions go to
[Discussions](https://github.com/Franklyn-R-Silva/drawer_rail/discussions/categories/q-a).
Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

MIT — see [LICENSE](LICENSE).
