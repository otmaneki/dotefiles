-- Entry point. Nothing is configured here; it only loads the pieces in order.
--
--   lua/config/    editor behaviour that does not depend on any plugin
--   lua/plugins/   plugin specs, one file per concern (lang/ holds language packs)
--   lua/util/      helper modules used by the files above
--   after/lsp/     per-server LSP settings (Neovim's native mechanism)
--   after/ftplugin per-filetype options and keymaps
--
-- README.md explains how to add a plugin, a language or a keymap.

require("config.options") -- sets the leader key, so it must come first
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
