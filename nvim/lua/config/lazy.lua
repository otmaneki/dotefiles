-- Plugin manager: install lazy.nvim on first start, then load every spec
-- returned by the files in lua/plugins/ and lua/plugins/lang/.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    local out = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })
    if vim.v.shell_error ~= 0 then
        error("Could not install lazy.nvim:\n" .. out)
    end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = {
        { import = "plugins" },
        { import = "plugins.lang" },
    },
    install = { colorscheme = { "tokyonight", "habamax" } },
    change_detection = { notify = false }, -- reload edited specs without a message each time
    rocks = { enabled = false }, -- no plugin here needs luarocks
    ui = { border = "rounded" },
})
