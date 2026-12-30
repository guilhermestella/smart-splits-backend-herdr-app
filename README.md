# smart-splits-backend-herdr-app

A [`smart-splits.nvim`](https://github.com/mrjones2014/smart-splits.nvim)
backend for [herdr-app](https://github.com/adriankarlen/herdr-app), enabling
smart split navigation and resizing inside herdr-app terminals from Neovim.

## Features

- Move focus between panes (`up`, `down`, `left`, `right`)
- Resize focused panes (`up`, `down`, `left`, `right`)
- Health check via `:checkhealth smart-splits-backend-herdr-app`
- Compatible with `smart-splits.nvim` backend protocol v3.0.0

## Requirements

- [Neovim](https://neovim.io/) >= 0.10
- [smart-splits.nvim](https://github.com/mrjones2014/smart-splits.nvim) >= 3.0.0
- [herdr-app](https://github.com/adriankarlen/herdr-app) installed and on your
  `$PATH`
- [`hc`](https://github.com/adriankarlen/herdr-app) (herdr core) installed and
  on your `$PATH`

## Installation

### [vim.pack](https://github.com/vim/vim.pack)

```lua
vim.pack.add {
  { src = "https://github.com/guilhermestella/smart-splits-backend-herdr-app" },
  { src = "https://github.com/mrjones2014/smart-splits.nvim" },
}

require("smart-splits").setup {
  backend = "smart-splits-backend-herdr-app",
}
```

## Usage

Once installed and configured with `backend = "smart-splits-backend-herdr-app"`,
set up your keymaps:

```lua
vim.keymap.set('n', '<C-h>', require('smart-splits').move_cursor_left)
vim.keymap.set('n', '<C-j>', require('smart-splits').move_cursor_down)
vim.keymap.set('n', '<C-k>', require('smart-splits').move_cursor_up)
vim.keymap.set('n', '<C-l>', require('smart-splits').move_cursor_right)
vim.keymap.set('n', '<A-h>', require('smart-splits').resize_left)
vim.keymap.set('n', '<A-j>', require('smart-splits').resize_down)
vim.keymap.set('n', '<A-k>', require('smart-splits').resize_up)
vim.keymap.set('n', '<A-l>', require('smart-splits').resize_right)
```

## Health check

Run `:checkhealth smart-splits-backend-herdr-app` to verify that the backend can
communicate with `herdr-app`.

## How it works

This plugin implements the `smart-splits.nvim` backend protocol by shelling out
to the `herdr-app` CLI:

- **move** — calls `herdr-app do pane.go` to shift focus in a direction, then
  verifies the focused pane changed via `herdr-app status`.
- **resize** — calls `herdr-app do pane.resize` with a pixel delta derived from
  the direction.
- **detect** — confirms `HC_TERMINAL_ID` is set and both `herdr-app` and `hc`
  are executable.
- **health** — runs detect and a `herdr-app status` call to report backend
  health.

## Herdr app mod

### smart-splits-backend-herdr-app

A herdr-app mod that gives your Neovim smart-splits keybindings a home inside
Herdr: pane navigation and resizing.

Bind keys in `keys.json`'s `global` section. When Neovim is focused, the mod
sends the key straight to the terminal so smart-splits.nvim handles it.
Otherwise Herdr moves or resizes the focused pane — and when there's nothing to
act on, it sends the key back to the terminal.

### Add it to your layout

The mod's `mod.json` sets `"place": "none"`, so it never docks on its own. Add a
zero-size block to any layout you want it active in (for example
`layouts/main.json`):

```json
{
  "id": "smart-splits",
  "type": "block",
  "content": { "mod": "smart-splits-backend-herdr-app" },
  "size": { "px": 0 }
}
```

The mod only receives keys while the shown layout contains its block.

### How it behaves

| Focused program   | What happens                                                                           |
| ----------------- | -------------------------------------------------------------------------------------- |
| Neovim            | The bound key is sent to the terminal; smart-splits.nvim handles navigation/resizing.  |
| Anything else     | Herdr moves (`pane.go`) or resizes (`pane.resize`) the focused pane in that direction. |
| Nothing to act on | The key is sent back to the terminal as a fallback.                                    |

The mod renders an invisible block (`w(0).h(0)`) and runs its logic entirely
through `nextCommand()`, so there's nothing to configure in the UI beyond the
layout block and key bindings.

### Neovim config

Tell smart-splits.nvim to hand off to Herdr when it reaches a pane edge, so the
same `Ctrl-h/j/k/l` keys move between Herdr panes instead of wrapping inside
Neovim:

```lua
require("smart-splits").setup {
    mux = {
        backend = {
            "smart-splits-backend-herdr-app",
        },
    },
}
```

With this, `ctx.direction` is one of `left`, `down`, `up`, `right`, matching the
`pane.go` directions Herdr accepts. The mod still sends the key straight to
Neovim when it's focused, so navigation inside Neovim works as usual; only edge
crossings fall through to Herdr.

### Check it

```sh
herdr-app check ~/.config/herdr-app/mods/smart-splits-backend-herdr-app
```

## Testing

The plugin uses [mini.test](https://github.com/echasnovski/mini.nvim) for unit
tests. Tests mock `vim.system` and `vim.fn.executable` so no real `herdr-app` or
`hc` processes are spawned.

Run the test suite:

```sh
make test
```

This installs `mini.nvim` into `.test-deps/` (gitignored) and runs the specs
headlessly with Neovim. Tests are also run on every push and pull request via
GitHub Actions against Neovim stable and nightly.

## License

[MIT](LICENSE)
