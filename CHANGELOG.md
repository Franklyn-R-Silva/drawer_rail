# Changelog

<!-- Add upcoming changes under a new "## Unreleased" heading. -->

## 0.11.2

- **Fixed: the drawer overflowed at the bottom in a very short window.** The
  `footerEntries` and the footer now shrink to the space below the header and
  the search, and scroll inside it. Where everything fits, nothing changes.

## 0.11.1

- **Fixed: a short `DrawerRailShellBar` title beside a search left a gap after
  the last action**; the search and the actions now reach the end of the bar.

## 0.11.0

Hover, smoothed out: found by sweeping the pointer over the live demo. A
minor version, because two controller getters now report a peek
differently.

- **Changed: a panel `railAutoCollapse` hid, back under the pointer, is a
  peek.** While it shows, `hoverHidden` stays `true` and `hoverPeeking` is
  `true`; `railCollapsed` reports `false`, as before. A page sized from
  `collapsed || hoverHidden` stays put through it, as `DrawerRailLayout`'s
  now does.
- **Changed: at desktop width `DrawerRailLayout` draws the drawer over the
  page**, so a peek can open over it (below). The drawer's shadow now falls
  on the page's edge even where the page is opaque.
- **Fixed: every row the pointer crossed flashed grey** (`hoverEffect:
  shadow`, the default, so `v1` and `v2`): the lift's shadow showed through
  its half-faded fill. The lift now fades in and out as one opaque layer.
- **Fixed: at desktop width every hover peek pushed the whole page aside.**
  With `DrawerRailLayout`, a peek — and a hidden panel coming back under the
  pointer — opens **over** the page; the page moves only when the drawer is
  pinned open or collapsed. In a plain `Row` it still reflows, so the README
  now points hover apps to the layout.
- **Fixed: sweeping the pointer down inline groups (`groupTrigger: hover`)
  cascaded.** A group closing behind the pointer pulled the rows below it
  up, and the still pointer opened whatever slid under it. Groups hover
  opens now stay open while the pointer is in the drawer and all close when
  it leaves; a hover open no longer closes another group, accordion or not.
- **Fixed: a quick click on a rail group** — within the hover open delay of
  reaching the rail — opened its flyout, which the peek then swept away.
- **Fixed: rail tooltips flashed** at the start of every peek in a hover
  rail; they now wait longer than the peek takes to open.
- **Fixed: `DrawerRailLayout` rebuilt the page when the window crossed its
  breakpoint**, losing its scroll position and anything typed.
- **Known:** pinning a peek open (the mode menu's *Expanded* while the rail
  peeks, or `setCollapsed(false)`) moves the page beside the panel in one
  frame rather than easing it there.

## 0.10.1

Bug fixes for 0.10.0, found by testing the live demo.

- **Fixed: a right-click on the collapse button on the web.** The browser's
  own context menu opened over the mode menu. `toggleWithContextMenu` and
  `toggleWithArrow` now turn it off while the pointer is over the button or
  the button has focus, and back on as soon as it leaves; an app that turned
  it off itself keeps it off.
- **Fixed: a nested group's submenu in a hover-opened rail flyout closed
  under the pointer**, taking the flyout with it.
- **Fixed: turning `railAutoCollapse` off left a panel it had hidden
  hidden**, until the pointer came back to the drawer.
- **Fixed: `v3` in dark mode** drew its selection bar in the same color as
  the selected item, and a hover tint that did not show on a dark surface.
  The selected item now takes `secondaryContainer` when the app sets no
  `selectedColor`.
- **Fixed: `DrawerRailTheme.compact()` made `v3` bigger.** It now never grows
  a size its base already has smaller.
- **Fixed: the shell bar's menu button stayed at the start** over a drawer on
  the right; it now sits over the rail on either side, right to left too.
- **Fixed: an overshooting `groupAnimationCurve`** (`Curves.easeOutBack`)
  failed an assert in debug builds when a `v2`/`v3` flyout opened, and a
  bouncing `animationCurve` (`Curves.elasticOut`) flickered between the rail
  and the panel while collapsing.
- **Docs:** a "Which option do I want?" table, a new "Collapse animations"
  section with ready-made presets, fuller sections on the design versions,
  the collapse button and its modes, accordion groups, rail overflow, hover,
  the shell bar and phones, and corrections where the README had drifted
  from the code.
- **Demo:** collapse-animation presets (try "Slow" to see `v1` and `v2`
  apart), "Close on exit" off at first so the switches show their effect,
  `v3` no longer hides what the "Flyout titles" and "More" switches do, a
  label long enough for "Wrap labels", and the hover switches take the rail
  back from a mode picked in the mode menu.

## 0.10.0

Everything new is opt-in: a drawer that sets none of it looks and moves as
it did in 0.9.

**API changes.** `DrawerLink.icon` and `DrawerGroup.icon` are now nullable,
and `DrawerGroup.children` is a `List<DrawerItem>` (links *and* groups).
Every call site keeps compiling; code that *reads* those fields may need a
`!`, or a `case DrawerLink()` where it assumed a link.
`DrawerRail.showCollapseButton` is deprecated in favor of `collapseButton`.

- **New: design versions.** `DrawerRailTheme.design` picks one, each kept as
  it shipped, and `DrawerRailTheme.version(...)` gives it its sizes and colors
  too:
  - `v1` — the drawer as it was, and still the default.
  - `v2` — the same look in fluid motion. The panel eases into the rail's
    shape instead of swapping: items narrow into rail buttons, labels fade
    without being squeezed into an ellipsis, captions thin to dividers, and
    the header and footer ease to their new height, so nothing below them
    jumps. Flyouts slide out of the rail, the collapse chevron turns over,
    and a badge's new count pops in.
  - `v3` — SAP Fiori Horizon's web side navigation, measured from SAP's own
    component: flat, 32 px rows, the selected item marked by a tint and a bar
    on its leading edge, a chevron that points along the row while closed,
    an arrow beside each group in the rail, a 300 ms width transition.
- **New: one collapse button, with the mode menu.** `collapseButton:` takes
  `DrawerCollapseButton.menu` (one button that opens the modes: expanded,
  collapsed, expand on hover), `.toggleWithContextMenu` (the chevron, with the
  modes on a right-click, a long press or Shift+F10), `.toggleWithArrow` (the
  chevron, with a small arrow for the modes), `.toggle` or `.none`. The mode
  lands in `DrawerRailController.mode`, the value to persist; build the
  controller with `mode:` to restore it.
- **New: `DrawerRailShellBar`**, an optional top bar after SAP's shell bar:
  a menu button that collapses the drawer (in any `DrawerCollapseButton`
  shape, mode menu included), then `logo`, `title`, `search` and `actions`
  slots. It goes in `Scaffold.appBar` in place of an `AppBar`, and takes the
  drawer's colors unless given its own.
- **New: `DrawerRailLayout`**, for phones: from 600 px wide it is the usual
  row, narrower the expanded panel opens over the page with a scrim (a tap,
  or Escape in the drawer, closes it; Tab stays out of the page meanwhile)
  instead of squeezing it.
- **New: responsive shell bar.** Its menu button sits over the rail's icons,
  its gutters grow with the screen, and below `searchCollapseWidth` the
  search folds into a button that opens it across the bar.
- **New: `cozy` for `v3`.** `DrawerRailTheme.version(DrawerRailDesign.v3,
  cozy: true)` uses SAP's touch density, 44 px rows. And with no header,
  `v2` and `v3` keep some air above the search instead of touching what is
  above the drawer.
- **New: nested groups**, up to three levels deep and more: inline in the
  panel, as submenus of the flyout in the rail. Search reaches every level,
  and an accordion keeps the groups a nested group is in open.
- **New: groups that navigate.** `DrawerGroup(onTap: ...)` makes the group a
  destination: its label opens it and selects it, its chevron alone expands
  it, and its rail flyout gets a header that navigates.
- **New: text-only items.** `icon` is optional; in the rail an item without
  one shows its first letter.
- **New: `footerEntries`**, pinned below the scrolling menu, drawn and
  collapsed like the rest — settings, help, a "create" action.
  `DrawerLink(emphasized: true)` draws one as an outlined action in
  `DrawerRailTheme.indicatorColor`, like SAP's Quick Create.
- **New theme options:** `DrawerRailTheme.compact()` (SAP's compact
  density), `dynamicWidth` (the panel narrows to its widest entry),
  `wrapLabels` (long labels wrap instead of being cut short), `flyoutHeader`
  (a flyout starts with its group's name), `railOverflow:
  DrawerRailOverflow.menu` (entries the rail has no room for move behind a
  "more" button), `iconSpacing`, `indicatorColor`, `modeIcon` and
  `overflowIcon`. New `DrawerRailLabels`: `modeTooltip`, `modeExpanded`,
  `modeCollapsed`, `modeExpandOnHover` and `moreTooltip`.
- **Fix: a rail button's tooltip sat on top of its own flyout.** It is
  dismissed when the flyout opens and stays hidden while it is open; the
  same goes for the mode button and its menu.
- **Docs:** a banner in the style of the author's other packages; new
  screenshots and GIFs of every design, the mode menu, nested groups, search
  and theming, from a black-and-white example app.

## 0.9.1

Bug fixes only; no API changes.

- **Fix: a crash when the rail peeked open under a pending flyout.** With
  `groupTrigger: hover` (the live demo's setup), a pointer reaching a group's
  rail button just as the rail peeked open let the flyout's timer fire on a
  button that was gone: an assert in debug builds, a null-check error in
  release.
- **Fix: a click could not close a flyout reopened after a peek.** The flyout
  torn down with the rail left a stale "opened by hover" mark, so the click
  meant to close it was read as pinning it.
- **Fix: turning hover off stranded the drawer.** Switching `railTrigger` from
  hover to click while the drawer was peeking open or auto-hidden left it that
  way; it now goes back to the pinned `collapsed` state.
- **Fix: search missed decomposed accents.** Text that spells `ã` as `a` plus
  a combining tilde, as some file systems and APIs hand it over, did not match
  `acao`. Combining marks are now ignored, which also folds a Turkish `İ`.
- **Fix: `showSearch: false` kept filtering.** A query typed before the field
  was turned off went on filtering the panel, with nothing on screen to clear
  it.
- **Fix: unreadable text on a custom badge color.** `badgeTextColor` and
  `badgeCountColor` changed only the pill; its text stayed the scheme's
  `onPrimaryContainer` / `onError`. A color of your own now gets black or
  white text, whichever reads on it.
- **Docs:** screenshots and GIFs of the panel, the rail and its flyouts,
  search, dark mode and a custom theme, recorded from the live demo; pub.dev
  now shows four screenshots. The README also says Enter skips disabled
  results, as it does.

## 0.9.0

`DrawerRail.theme` is now nullable, so code that reads the field (rather than
passing it) may need a `!` or a fallback. Every call site keeps compiling.

- **New: screen readers hear the drawer.** Links, group headers and rail
  buttons are buttons; the current item reads as selected, in the panel, the
  rail and a flyout; a group says whether it is open (#16).
- **New: `DrawerRailLabels.clearSearchTooltip`.** The clear-search button had
  no tooltip, so a screen reader announced it only as "button" (#13).
- **Search folds more accented letters**: Polish, Czech and Slovak, Nordic,
  Romanian, Turkish and Hungarian ones, so `lodz` finds `Łódź` (#14).
- **New: register `DrawerRailTheme` once in `ThemeData.extensions`.** It is
  now a `ThemeExtension`, so a drawer with no `theme:` picks it up, and light
  and dark themes animate it with the rest of the app. An explicit `theme:`
  still wins. `DrawerRail.theme` is now nullable (#40).
- **New: `DrawerRailLabels.fromMaterial`.** Takes the search hint and the
  tooltips, the clear button's included, from `MaterialLocalizations`,
  already translated in every language `flutter_localizations` ships (#41).
- **New: disabled links.** `DrawerLink(enabled: false)` draws the link muted
  and makes it inert: no tap, no hover activation, no Tab stop (#43).
- **New: search from the keyboard.** Enter opens the first result that is
  not disabled; Escape
  clears the field, and on an empty field ends a search the rail's button
  opened (#39).
- **New: duplicate entry ids fail loudly in debug builds** instead of
  highlighting two items at once (#42).
- **Fix: a trailing space found nothing.** Phone keyboards add one after a
  suggestion, so `Settings ` showed "No results found"; the query is now
  trimmed (#38).
- **Fix: a text badge's dot vanished on the selected rail item**, drawn in
  the same color as the pill under it (#35).
- **Fix: right-to-left layout.** Group children are indented from the start
  edge, a badge keeps its gap from the label, and the rail dot mirrors (#36).
- **Fix: `AnimatedPressCard(onTap: null)` was still a Tab stop** and showed a
  splash when pressed (#37).

## 0.8.1

No API changes: this release brings the new README and docs to pub.dev.

- **Requires Flutter 3.32.** The package claimed `flutter: ">=3.24.0"`, but
  earlier versions failed to compile (3.24–3.26) or misbehaved with
  hover-opened rail flyouts (3.27–3.31). The floor is now
  `flutter: ">=3.32.0"`, and CI tests on exactly that version.
- **[Live demo](https://franklyn-r-silva.github.io/drawer_rail/):** the
  example app, running in your browser.
- Releases are now published to pub.dev by GitHub Actions.
- New contributor docs: a quick-start in `CONTRIBUTING.md`, issue forms and a
  shorter PR template.

## 0.8.0

- **New: size the chrome around the header, search and footer.** On short
  screens the drawer's fixed spacing above and below the header and search
  field took room the menu needed. `DrawerRailTheme.headerPadding`,
  `railHeaderPadding` and `searchPadding` now set it; the defaults are the
  values that were hard-coded before, so existing drawers look the same.
- **New: `DrawerRailTheme.footerMaxHeight`.** Caps the footer; content taller
  than that scrolls inside it instead of squeezing the menu. Unset by default,
  which keeps the footer at its natural height.

## 0.7.0

- **New: accordion groups.** `DrawerRailController(accordion: true)` keeps at
  most one group open: expanding a group — by click, by hover or through
  `toggleGroup`/`setGroupExpanded` — collapses the one that was open, in a
  single notification. Off by default, so existing drawers behave as before.
  Apps that wanted this used to subclass the controller and override both
  methods.

## 0.6.1

- **Fix: a rail flyout still overlapped the rail.** 0.5.0 moved it beside the
  button, but measured from the button's slot, which ends inside the rail by
  the theme's `contentPadding`. With the default padding the flyout covered
  the rail's last 4px; on a rail and flyout of the same color it read as glued
  to the rail instead of opening beside it. It now clears the rail's edge by
  the gap, on either side, and follows a custom `contentPadding`. The test
  that let the overlap through (it accepted 8px of it) now asks for none.

## 0.6.0

Fixes for what the apps built on the drawer ran into in production — read off
their workarounds, their tests and their changelogs — plus a fresh bug hunt.
Every fix below is pinned by a regression test, and the crashes and hover bugs
were each reproduced by a failing test before being fixed. The suite grew from
52 tests to 75.

### Breaking-ish

- **`DrawerRailTheme.hoverAdaptive()` no longer opens groups on hover.** Every
  app on the preset switched that back off with a `copyWith`: an inline group
  opening on the way to another item pushes that item down and out from under
  the pointer. Pass `groupTrigger: DrawerActivationMode.hover` to get the old
  behavior back.
- **The rail's search button no longer pins the drawer open.** It opens the
  panel for the search only; picking a result or tapping outside puts back the
  rail. Searching from a rail the user had pinned collapsed used to save
  "expanded" as their preference.
- `ResolvedDrawerRailTheme.surfaceVariantColor` is deprecated in favor of
  `mutedColor`, and the resolved theme's constructor takes `mutedColor`
  instead. Only matters if you build a `ResolvedDrawerRailTheme` by hand.

### Crashes

- **Fix: with reduced motion on, opening a group threw** "RenderAnimatedSize
  was mutated in its own performLayout". `AnimatedCrossFade` cannot run at the
  zero duration reduced motion resolves to; the children are now simply shown
  or not. Measured on 0.4.0 and still present on 0.5.0.
- **Fix: removing the drawer mid-peek broke any shell listening to the
  controller** with "setState() called when widget tree was locked". 0.5.0's
  teardown reset notified from `dispose`; it now runs once the frame is over.
  Swapping the drawer's controller hands the old one back clean the same way.

### Hover

- **Fix: clicking a group hover had already opened shut it.** Hover opens a
  group in 120ms, quicker than anyone clicks, so the click a user aimed at a
  closed group nearly always toggled it closed again. It now pins it open —
  inline and in the rail alike.
- **Fix: a rail flyout opened by click closed as soon as the pointer left
  it,** contradicting `groupTrigger`'s own docs. Only what hover opened closes
  on exit now, as with inline groups.
- **Fix: the panel closed mid-word** when the pointer drifted off while typing
  in the search field, taking the field with it. A focused field now holds the
  panel open; the close runs once it lets go of focus.
- **Fix: a menu opened from the header closed when a hover peek ended.** The
  header was a `Row` in the panel and a `Column` in the rail, so collapsing
  tore it down; it now keeps its place in the tree, and apps no longer need a
  `GlobalKey` to keep header state alive.
- Add `DrawerRailController.setHoverHold` / `hoverHeld`: hold a hover-opened
  drawer open while an overlay of your own is up (a header menu, a footer
  popup). The close is put off, not dropped. `resetHoverState` clears it too.

### Theming

- **Fix: `iconColor` never reached link icons in the panel** — they took
  `labelColor` — while group headers and the rail did use it.
- **Fix: flyout items ignored the theme.** They now show the selected pill,
  the danger tint, badges, `labelColor` and the label text styles, like their
  counterparts in the panel.
- Add `DrawerRailTheme.mutedColor` for the secondary chrome (collapse/expand
  and search buttons, the search field's icon, hint and clear button, group
  chevrons, "no results"), `dividerColor` and `focusColor`. Apps had to wrap
  the drawer in a `Theme` overriding the whole `ColorScheme` to recolor these.
- The search field's typed text follows `labelColor`, so it no longer comes out
  dark on dark in a dark drawer inside a light app.
- Add `focusColor` to `AnimatedPressCard`.

### Layout and accessibility

- **Fix: the safe-area inset was applied to the drawer's inner edge too,** so a
  landscape notch on the far side knocked the rail icons off centre. Only the
  outer edge honours it now.
- **Fix: keyboard focus on a rail button showed nothing.** The label is only a
  tooltip in the rail; it now appears when the button takes keyboard focus.
- **Fix: under an app-wide `SelectionArea`, dragging across the drawer left a
  selection trail** over the labels. The drawer now opts out of selection.

### Selection

- Add `DrawerRail.selectOnTap` (default `true`). Turn it off when the route
  drives the selection: selecting on tap marked a pushed link in the menu of
  the screen underneath, which then showed the wrong item on the way back.
- Add `selectedIcon` to `DrawerLink` (shown while selected) and `DrawerGroup`
  (shown while one of its children is), and `DrawerGroup.contains`. Apps were
  rebuilding their entries on every selection just to swap icons.

### Housekeeping

- The rail search button's deferred focus request no longer touches a focus
  node the drawer already disposed.
- README: route-driven selection, holding the drawer open for your own
  overlays, the new colors, and the hover preset as it now behaves.

## 0.5.0

A bug-hunting release: everything below except the new API was found by reading
the widget back against what its own comments claimed it did, then written up as
a failing test first. The suite grew from 36 tests to 52.

### Hover, when the pointer keeps moving

- **Fix: sweeping from one group to the next stranded the first one open.** All
  groups shared a single timer, so entering the second group cancelled the
  pending close of the one just left — and it then stayed open for good, since
  the bookkeeping had already moved on. Each group now keeps its own timer.
- **Fix: in the collapsed rail, the same bug meant the next flyout never opened
  at all** — the shared timer resolved to the wrong action. Rail flyouts now
  swap cleanly, and only one is ever open at a time.
- **Fix: a rail flyout opened straight over the buttons below it**, so the group
  underneath an open one could not be reached — fatal with `groupTrigger:
  hover`, where the pointer has to travel through the overlay to get anywhere.
  Flyouts now open *beside* the rail, and mirror correctly with
  `position: right`.
- **Fix: a drawer torn down mid-peek left `hoverPeeking` stuck on**, so a
  controller outliving the drawer reported the wrong `railCollapsed` from then
  on. `DrawerRail` now hands the controller back clean.
- **Fix: a group with no children opened an empty flyout.** It now opens
  nothing.

### Layout

- **Fix: the content slid sideways for the whole collapse/expand animation.**
  The `OverflowBox` meant to lay the content out at its target width inherited
  the animating container's tight `minWidth` as a floor, so it never did — the
  content was laid out at the animating width and centred instead. It is now
  anchored against the edge that does not move, so the rail is *revealed*
  rather than squeezed: no re-wrapping, no mid-animation ellipsis, no drift.
  With `position: right` the anchor flips with it.

### Search

- **Fix: searching a group's name found nothing.** Only children were matched,
  so `Reports` came back empty unless a child happened to carry the word too. A
  group that matches now offers all of its children.
- **Fix: a query left running behind the rail silently filtered the panel the
  next time it opened**, with nothing on screen to explain the missing entries.
  Pinning the drawer collapsed now clears the search. A hover peek or auto-hide
  is transient and deliberately leaves what you typed alone.

### Motion and accessibility

- **Fix: `pressedScale` was captured once in `initState`**, so changing it — or
  a theme change that changed it — went unnoticed for the life of the card.
- **Fix: reduced motion did not reach the press micro-scale.** Items went on
  shrinking under the pointer even with `MediaQuery.disableAnimations` set. A
  scale is movement however short its duration, so `DrawerRailTheme.resolve`
  now forces `pressedScale` to `1` under reduced motion rather than merely
  running it faster.
- Add `DrawerRailTheme.pressAnimationDuration` and the matching parameter on
  `AnimatedPressCard` (default 140ms), so the press micro-scale is as tunable
  as every other animation.

### Housekeeping

- Add `DrawerRailController.resetHoverState()`: clears `hoverPeeking` and
  `hoverHidden` without touching the pinned `collapsed`. `DrawerRail` calls it
  on teardown; it is a no-op on an already-disposed controller, so teardown
  order stays the caller's to choose.
- Add `DrawerRailLabels.copyWith`, and value equality on `DrawerRailLabels` and
  `DrawerBadge` — they can now be asserted on directly in tests.
- **Fix: per-group state grew without bound.** Menu controllers and timers for
  groups that no longer exist are now dropped when `entries` changes.
- **Fix: a dartdoc link pointed at `NovaDrawer`**, a type that does not exist —
  a leftover from an old rename.
- README: a section of its own for search, the pub.dev badge now that the
  package is published, and the reduce-motion and flyout behavior documented as
  it now actually is.

## 0.4.0

### Hover: opening *and* closing

- Add `DrawerRailTheme.hoverAdaptive()`, a one-line preset that makes the drawer
  pointer-driven: rail and groups switch to hover, `railAutoCollapse` turns on,
  and `linkTrigger` deliberately stays on `click`. Pass `base:` to layer it over
  your own styling.
- Add `DrawerRailTheme.railAutoCollapse` (default `false`) and
  `hoverAutoCollapseDelay` (default 450ms). With `railTrigger: hover`, leaving
  the drawer now also closes one the user left *expanded*, making hover
  symmetric. Off by default because it takes away a panel someone pinned open.
- Add `DrawerRailController.hoverHidden` and `setHoverHidden`, the mirror of
  `hoverPeeking`. Like a peek, an auto-collapse never writes `collapsed`, so the
  state you persist still survives a passing mouse.
- Fix: a group opened by hover now closes when the panel itself closes, instead
  of still sitting open the next time the drawer is revealed.
- Fix: an explicit collapse/expand now also cancels an auto-hide in flight, not
  just a peek.

### Cursors

- Add `DrawerRailTheme.clickableCursor` (default `SystemMouseCursors.click`) and
  `inertCursor` (default `SystemMouseCursors.basic`), plus matching parameters
  on `AnimatedPressCard`. Every clickable surface now *states* its cursor rather
  than inheriting one, and the drawer's own chrome states the arrow — so the
  pointer reliably reverts when it leaves an item.

### Motion

- Add `groupAnimationCurve`, `hoverAnimationDuration` and `hoverAnimationCurve`.
- Fix: the group unfold used a linear height tween, which read as mechanical
  next to the eased width animation. It and the chevron rotation now follow
  `groupAnimationCurve`.
- Fix: the item hover shadow/tint appeared and vanished in a single frame. It
  now fades over `hoverAnimationDuration`.
- Fix: hovering a **selected** item replaced its pill color with the drawer
  surface. An already-opaque background is now kept as the shadow's backing
  surface, so the pill keeps its color and just lifts.
- Items now spring back from a press with a slight overshoot instead of easing
  flatly back to size.
- Honour `MediaQuery.disableAnimations`: every animation duration collapses to
  zero when the platform asks for reduced motion. Hover *delays* are kept — they
  gate an interaction, not a motion effect. `DrawerRailTheme.resolve` takes a
  new optional `reduceMotion` flag.

### Other

- Add `DrawerRailTheme.copyWith`.
- The hover-shadow regression helper moved back to matching `AnimatedContainer`,
  because the card genuinely renders one now. The 0.3.0 note below was correct
  at the time and is simply no longer true.
- Rewrite the README: every theme field now documents what it turns on and what
  visibly moves, and the example app got live switches for **Open on hover** and
  **Close on exit**.

## 0.3.0

- Add `DrawerActivationMode` (`click` / `hover`) and three theme fields that
  choose how each interaction is triggered on web and desktop:
  `DrawerRailTheme.railTrigger` (pointer peeks the collapsed rail open),
  `groupTrigger` (pointer opens groups inline and as rail flyouts) and
  `linkTrigger` (pointer activates a link after a dwell). All default to
  `click`, so existing behavior is unchanged.
- Add `hoverOpenDelay`, `hoverCloseDelay` and `hoverSelectDelay` to tune the
  hover timings. The close delay is what lets the pointer travel from a rail
  button to its flyout without the menu snapping shut.
- Add `DrawerRailController.hoverPeeking`, `railCollapsed` and
  `setGroupExpanded`. A hover peek widens the rail *without* changing
  `collapsed`, so the state you persist survives a passing mouse; read
  `railCollapsed` for the width actually on screen.
- Hover never replaces tap: every item stays clickable in every mode, so touch
  platforms — where hover events never fire — are unaffected.
- Fix two hover regression tests that were passing vacuously: the helper looked
  for an `AnimatedContainer` under `AnimatedPressCard`, which renders a plain
  `Container`, so it never inspected anything.

## 0.2.1

- Fix visual bug where hover effect was applied as an overlay affecting foreground legibility. Hover now strictly alters the background color using InkWell, keeping text and icons at 100% opacity.

## 0.2.0

- Add `DrawerRailTheme.hoverEffect` (`DrawerHoverEffect.shadow` / `.highlight` /
  `.none`) so the item hover feedback can be switched or turned off, plus
  `hoverHighlightColor` for the highlight variant.
- Fix the murky/cloudy look of the hover shadow: in `shadow` mode an opaque
  surface is now painted behind the card, so the shadow reads as a lift instead
  of a colored haze bleeding through transparent items.

## 0.1.0

Initial release.

- `DrawerRail`: collapsible side navigation drawer with an expanded panel and a
  narrow icon rail.
- Built-in diacritic-insensitive search, uppercase section headers, selected
  pill, text/count badges, inline-expandable groups and collapsed flyout menus.
- `DrawerRailController` (`ChangeNotifier`) for collapse, selection and group
  state — no external state-management dependency.
- `DrawerRailLabels` for localizing the built-in chrome.
- Customizable header and footer slots via builders.
- Fully customizable `DrawerRailTheme`, falling back to the ambient
  `ColorScheme`:
  - Sizing/spacing: `expandedWidth`, `railWidth`, `iconSize`, `railIconSize`,
    `railItemHeight`, `borderRadius`, `itemBorderRadius`, `contentPadding`,
    `itemPadding`, `groupChildIndent`.
  - Text styles: `labelTextStyle`, `selectedLabelTextStyle`, `sectionTextStyle`,
    `badgeTextStyle`, plus `sectionUppercase`.
  - Chrome icons: `collapseIcon`, `expandIcon`, `searchIcon`, `clearSearchIcon`,
    `groupTrailingIcon`.
  - Motion: `animationDuration`, `animationCurve`, `groupAnimationDuration`,
    `pressedScale`.
  - Layout: `DrawerRailPosition` (`left` / `right`).
- `DrawerRail.searchDecoration` to fully override the search field, and
  `DrawerRail.showFooterDivider`.
