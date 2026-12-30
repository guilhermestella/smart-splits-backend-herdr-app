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
- [smart-splits.nvim](https://github.com/mrjones2014/smart-splits.nvim)
- [herdr-app](https://github.com/adriankarlen/herdr-app) installed and on your
  `$PATH`
- [`hc`](https://github.com/adriankarlen/herdr-app) (herdr client) installed and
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
