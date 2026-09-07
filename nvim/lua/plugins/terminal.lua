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

            local Terminal = require("toggleterm.terminal").Terminal
            local lazygit = Terminal:new({
                cmd = "lazygit",
                hidden = true,
                direction = "float",
                on_open = function()
                    vim.cmd("startinsert!")
                end,
            })

            vim.keymap.set("n", "<leader>gs", function()
                lazygit:toggle()
            end, {})
        end
    },
}
