# Neovim config

Needs Neovim 0.13 or newer, `git`, a C compiler, [`tree-sitter` CLI](https://github.com/tree-sitter/tree-sitter),
`ripgrep` and a [Nerd Font](https://www.nerdfonts.com). Everything else (plugins, language servers, debuggers)
installs itself on first start.

## Finding your way around

| Key | What it does |
| --- | --- |
| `<Space>` then wait | popup with every key that can follow (works after any prefix: `g`, `z`, `]`, ...) |
| `<Space>?` | keys that only exist in the current buffer |
| `<Space>fk` | search all keymaps |
| `<Space>fH` | search Neovim's help |

`<Space>` is the leader key. Groups: `b` buffers, `c` code, `d` debug, `f` find, `g` git, `h` hunks, `r` rename / run,
`t` tests / terminal, `u` toggles, `x` diagnostics.

## Layout

```
init.lua                 loads the four files in lua/config/, nothing else
lua/config/
  options.lua            editor options, diagnostics display
  keymaps.lua            keymaps that need no plugin
  autocmds.lua           autocommands that need no plugin
  lazy.lua               plugin manager bootstrap
lua/plugins/             one file per concern; every file returns a list of plugin specs
  colorscheme.lua        theme                      formatting.lua   format on save
  ui.lua                 statusline, tabs, which-key linting.lua      linters
  editor.lua             tree, terminal, todo, ...  test.lua         test runner
  telescope.lua          fuzzy finder               debug.lua        debugger
  git.lua                signs, diffs, fugitive     treesitter.lua   parsers
  lsp.lua                language servers, Mason    completion.lua   completion menu
  lang/                  one file per language: go.lua, rust.lua, markdown.lua, d2.lua
lua/util/                helper functions used by keymaps (go.lua, docker.lua, lsp.lua)
after/lsp/<server>.lua   settings for one language server
after/ftplugin/<ft>.lua  options and keymaps for one filetype
golangci.yml             golangci-lint rules used in every Go project
```

Any `.lua` file dropped into `lua/plugins/` or `lua/plugins/lang/` is picked up automatically.

## Recipes

### Change the theme

Edit `colorscheme` at the top of `lua/plugins/colorscheme.lua` (`tokyonight`, `tokyonight-moon`,
`tokyonight-storm`, `tokyonight-night`, `tokyonight-day`, `gruvbuddy`, `gruber-darker`). `<Space>fc` previews themes live.

### Add a plugin

Add a spec to the file it belongs to, or create a new file in `lua/plugins/`:

```lua
return {
    {
        "author/plugin.nvim",
        cmd = "PluginCommand",             -- load on a command ...
        keys = {                           -- ... or on a key (this also documents the key)
            { "<leader>cx", "<cmd>PluginCommand<CR>", desc = "What it does" },
        },
        opts = {},                         -- passed to require("plugin").setup()
    },
}
```

Restart Neovim; the plugin installs itself. `:Lazy` shows what is installed and why each plugin was loaded.

### Add a keymap

- no plugin involved: `lua/config/keymaps.lua`
- for a plugin: the `keys` list of that plugin's spec
- only for one filetype: `after/ftplugin/<filetype>.lua` (see `after/ftplugin/go.lua`)

Always give it a `desc`; that is what the popup and `<Space>fk` show.

### Add a language

Create `lua/plugins/lang/<language>.lua`. Each entry adds to a list owned by a core file, so use only the
lines you need:

```lua
-- lua/plugins/lang/python.lua
return {
    -- parser for highlighting and indentation (optional: unknown ones install on first use)
    { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "python" } } },

    -- language servers, by nvim-lspconfig name; installed by Mason
    { "neovim/nvim-lspconfig", opts = { servers = { "ruff" } } },

    -- other tools, by Mason package name
    { "mason-org/mason.nvim", opts = { ensure_installed = { "debugpy" } } },

    -- formatter; `autoformat` also formats on save, `code_actions_on_save` runs LSP actions first
    {
        "stevearc/conform.nvim",
        opts = {
            formatters_by_ft = { python = { "ruff_format" } },
            autoformat = { "python" },
            code_actions_on_save = { python = { "source.organizeImports" } },
        },
    },

    -- linter that is not a language server
    { "mfussenegger/nvim-lint", opts = { linters_by_ft = { python = { "mypy" } } } },

    -- name a key group in the popup
    { "folke/which-key.nvim", opts = { spec = { { "<leader>p", group = "python" } } } },
}
```

`lang/go.lua` is a complete example with tests and debugging.

### Configure a language server

Create `after/lsp/<server>.lua` returning the settings to change (`after/lsp/gopls.lua` is an example).
They are merged over the defaults from nvim-lspconfig. `:checkhealth vim.lsp` shows the result and
`:lsp restart` applies a change without restarting Neovim.

### Settings for one project

Put a `.nvim.lua` at the project root. The first time, Neovim reports untrusted code: choose `v` to view the
file, run `:trust`, and restart. From then on it runs on every start in that directory (until the file changes):

```lua
-- different build tags for this repository
vim.lsp.config("gopls", { settings = { gopls = { buildFlags = { "-tags=e2e" } } } })
-- no format on save here
vim.g.autoformat = false
```

### Format on save

Only filetypes listed in `autoformat` are formatted on save (Go and Zig today). `<Space>gf` formats any
buffer on demand, `<Space>uf` switches format-on-save off and on for the session.

## Maintenance

| Command | Purpose |
| --- | --- |
| `:Lazy` | plugins: `U` update, `S` sync, `P` profile startup |
| `:Lazy restore` | go back to the versions in `lazy-lock.json` |
| `:Mason` | language servers and tools |
| `:checkhealth` | diagnose problems (`:checkhealth vim.lsp`, `:checkhealth lazy`, ...) |
| `:ConformInfo` | which formatter runs for this buffer, and why not |
| `:TSUpdate` | update parsers |

`lazy-lock.json` records the exact plugin versions; keep it with the config to be able to roll back.

A plugin that tracks a branch instead of release tags (barbar, telescope-live-grep-args) does so because
its last release predates a fix needed by current Neovim; the comment next to it says which.
