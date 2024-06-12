vim.cmd("set expandtab")
vim.cmd("set tabstop=4")
vim.cmd("set softtabstop=4")
vim.cmd("set shiftwidth=4")
vim.cmd("set number relativenumber")
vim.g.mapleader = " "
vim.keymap.set('i', 'jj', '<ESC>', {})
vim.keymap.set('n', '<leader>t', '<cmd>:ToggleTerm autochdir=false size=20 direction=float name=terminal<CR>', {})
vim.keymap.set('n', '<leader>v', ':vsplit<CR>', {})
vim.keymap.set('n', '<leader>h', ':nohlsearch<CR>', {})
-- FIXME: This is just a hacky solution need to return proper Lua module from the original file and do just some small mapping here
vim.keymap.set('n', '<leader>fi', ':lua require("docker-extension").show_docker_images({})<CR>')
vim.api.nvim_set_keymap('n', '<leader>im', [[<cmd>lua require'telescope'.extensions.goimpl.goimpl{}<CR>]], {noremap=true, silent=true})
