-- Colorschemes. Change `colorscheme` to switch theme; every theme listed in this
-- file is installed and only the active one is loaded at startup.
--
--   tokyonight         tokyonight-night | -storm | -moon | -day pick a variant
--   gruvbuddy          (colorbuddy.nvim)
--   gruber-darker
--
-- <leader>fc previews all of them live without changing this default.
local colorscheme = "tokyonight"

return {
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000, -- load before everything else so other plugins see its highlights
        opts = {
            style = "moon", -- what plain "tokyonight" means: moon | storm | night | day
        },
        config = function(_, opts)
            require("tokyonight").setup(opts)
            vim.cmd.colorscheme(colorscheme)
        end,
    },

    -- Alternatives, loaded on demand by :colorscheme
    { "tjdevries/colorbuddy.nvim", lazy = true },
    { "blazkowolf/gruber-darker.nvim", lazy = true },
}
