return {
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        config = function()
            require("toggleterm").setup({
                autochdir = false,
                direction = 'float',
                  float_opts = {
                    border = 'single',
                    title_pos = 'center',
                  },
            })
        end
    },
}
