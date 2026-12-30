# smart-splits-backend-herdr-app

A Herdr mod that gives Neovim/Vim-style smart-splits keybindings a home inside
Herdr: Ctrl-h/j/k/l move the focused pane between panes and Alt+arrows resize
it. When Neovim or Vim is focused, the bound key is sent straight to the
terminal so smart-splits.nvim handles navigation and resizing; when Herdr has
nothing to act on, the key falls back to the terminal. The mod draws nothing —
an invisible block in the layout, all logic through key commands.

![smart-splits-backend-herdr-app](preview.png)

## What you see

Nothing visible. The mod's `mod.json` sets `"place": "none"`, so it never docks
on its own. You add one zero-size block to any layout you want it active in
(example below under Built from), sized `{ "px": 0 }`, id `smart-splits`,
content `{ "mod": "smart-splits-backend-herdr-app" }`. When the shown layout
contains that block, the mod receives keys; without it, the bindings do nothing.
There are no colors, panes of its own, UI text, popups, dialogs or overlays. The
screenshot shows the kind of window it acts on: split terminal panes, one of
them running Neovim.

## How it behaves

Eight commands, each bound to a key in `keys.json`'s `terminal` section. The
bound key is also what gets sent to Neovim/Vim when focused, and what falls back
to the terminal when Herdr has nothing to act on.

| Focused program   | What happens                                                                                  |
| ----------------- | --------------------------------------------------------------------------------------------- |
| Neovim / Vim      | The bound key is sent to the terminal with `terminal.send_key`; smart-splits.nvim handles it. |
| Anything else     | Herdr moves (`pane.go`) or resizes (`pane.resize`) the focused pane in that direction.        |
| Nothing to act on | The key is sent back to the terminal as a fallback.                                           |

- `move-left/down/up/right` → `pane.go {direction}` moves focus to the
  neighboring pane.
- `resize-left/down/up/right` → `pane.resize {direction}` resizes the focused
  pane by the default 40 px.

No agent statuses (working, blocked, done, idle) are shown — the mod has no UI
and never opens popups, dialogs or overlays; that is expected, not a missing
feature.

## Built from

One mod folder, `mods/smart-splits-backend-herdr-app/`, no `layouts/` folder
(the mod ships no layout of its own).

- `mod.json`: `{ "place": "none" }` — the mod never docks; it only receives keys
  while a layout showing its block is active.
- `main.js`: a `gpui-kit` `View` importing `View, div` from `gpui-kit` and
  `focused, keys, nextCommand, panes, run, terminals` from `herdr`.
  - `init` spawns a background loop on `nextCommand()` waiting for commands
    `smart-splits-backend-herdr-app.move-…` and
    `smart-splits-backend-herdr-app.resize-…`.
  - `handle` looks up `{ action, direction }` in a command map; if Neovim/Vim is
    focused it runs `terminal.send_key { keys, terminal }` with the bound key,
    otherwise `pane.go { direction }` or `pane.resize { direction }`. Neovim/Vim
    detection reads `terminals()[i].program` and `panes()[i].program` (`.key` /
    `.name`).
  - `render` returns `div().id("smart-splits-backend-herdr-app").w(0).h(0)` — an
    invisible block.

No shipped mods are used, and the mod itself runs no programs (the optional
Neovim edge handoff in `herdr-app do pane.go` lives in the user's Neovim config,
not this mod). Art: none.

Layout block to add to any layout (e.g. `layouts/main.json`):

```json
{
  "id": "smart-splits",
  "type": "block",
  "content": { "mod": "smart-splits-backend-herdr-app" },
  "size": { "px": 0 }
}
```

keys.json snippet — merge into the `terminal` section; do not replace keys the
person already uses:

```json
{
  "terminal": {
    "ctrl-h": "smart-splits-backend-herdr-app.move-left",
    "ctrl-j": "smart-splits-backend-herdr-app.move-down",
    "ctrl-k": "smart-splits-backend-herdr-app.move-up",
    "ctrl-l": "smart-splits-backend-herdr-app.move-right",
    "alt-left": "smart-splits-backend-herdr-app.resize-left",
    "alt-down": "smart-splits-backend-herdr-app.resize-down",
    "alt-up": "smart-splits-backend-herdr-app.resize-up",
    "alt-right": "smart-splits-backend-herdr-app.resize-right"
  }
}
```

## Watch out

- The mod only receives keys while the shown layout contains its block. No
  block, no keys: bindings silently do nothing until the block is added and the
  layout is shown.
- A fresh build with the block missing passes `herdr-app check` but does nothing
  — the block must be in the layout tree.
- `ctrl-h/j/k/l` are plain ctrl+letters programs may otherwise use (readline
  word movement, Vim itself); `alt-left/right` can clash with AltGr on Windows.
  Tell the person what typing they give up.
- Neovim/Vim detection depends on `program.key` / `program.name`; if Neovim runs
  unlabeled or under a wrapper, keys go to Herdr's pane move/resize instead of
  being sent through.
- `pane.go` does nothing on a tab with one pane; `pane.resize` moves the nearest
  border by 40 px and can hit a pane's min size.
- Assumes a running Herdr app where `gpui-kit.d.ts` and `herdr.d.ts` (rewritten
  every start) are the type truth.

## Done when

- `herdr-app check mods/smart-splits-backend-herdr-app` prints "check passed".
- The block is added to a layout, `layout.switch` to it, and Ctrl-h/j/k/l move
  focus between panes (visible focus moves) while Alt+arrows resize them (panes
  change size).
- With Neovim or Vim focused in a pane, the same keys reach Neovim instead
  (cursor moves inside Neovim, pane stays put).
- At a pane edge with nowhere to go, the key falls through to the terminal
  program.
- Removing the block from the layout makes the same bindings stop doing anything
  in Herdr.
