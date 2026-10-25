# Search keyboard parity with Dukkan — 2026-10-24

Baseline: citrineio/zaman-pegasus `578121f0dc333e6069be0a81873d52b927e6d072`.
Reference: citrineio/dukkan `98830fdc72d5a90e88646babf0a41c098eb9a0ff`,
`qml/Main.qml` and `src/gamepadbridge.cpp`.

The three layouts, their key order, quick Delete, layout cycling, and Back/Start
finish behavior match Dukkan. Pegasus retains its configured role mappings,
theme palette, system/Favorites scope, saved search and existing input limit.
The heading indicator supports pointer-driven layout switching. A live count
uses the same library filtering function as the result grid.

The reference repository's IBM Plex Mono asset is only 35,328 bytes despite font
table offsets extending beyond 135,000 bytes. Rendering showed blank Latin key
labels. This update uses the normal UI font for search labels and adds an
optional keyFont override to NavigationLegend; it does not replace font assets
or change other screens' font choices.

## Validation

- Qt 5.15.19: actual Shell QML tested with mock Pegasus bindings and synthetic
  gamepad key events through the Qt event path.
- Lowercase, uppercase and symbol input; cycling; all row edges; pointer layout
  switching, typing and completion; character limit; surrogate-pair deletion.
- Configured Details/Filters remapping; ordinary physical letters; control-chord
  suppression; query retention; Back/Start/Escape completion; scope and count.
- Existing launch, focus, Favorites, provider refresh, model edge cases and
  10,000-game navigation checks.
- Pointer hit areas at 1280×720, 1280×800, 1920×1080 and 2560×1440.
- Offscreen visual review of lowercase and symbols; no QML runtime errors.

On-device acceptance is still required: confirm actual controller bindings,
Guide-menu interaction, perceived latency and text rendering in Pegasus.

## Apply without rebuilding

The companion bundle's apply.py installs only components/Shell.qml,
components/NavigationLegend.qml and lib/Hints.js. It verifies the baseline,
backs up the current versions and supports rollback. It leaves theme.qml and
refresh-signal directories in place. Preview/test/documentation changes are
included in the source patch for later publication.
