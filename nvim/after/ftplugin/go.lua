-- Keymaps that only exist in Go buffers. The work is done in lua/util/go.lua.

local go = require("util.go")

local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buf = 0, desc = desc })
end

map("n", "<leader>cd", go.doc_under_cursor, "Go doc for symbol under cursor")
map("n", "<leader>ii", go.implement_interface, "Implement interface (type its name)")
map("n", "<leader>im", function()
    require("telescope").extensions.goimpl.goimpl({})
end, "Implement interface (pick from a list)")
map("n", "<leader>mt", function()
    go.modify_tags(false)
end, "Add / remove struct tags (line)")
map("x", "<leader>mt", function()
    go.modify_tags(true)
end, "Add / remove struct tags (selection)")
map("n", "<leader>lf", go.lint_fix, "Apply golangci-lint fixes to this file")
