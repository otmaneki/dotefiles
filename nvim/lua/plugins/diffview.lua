return {
    {
        "sindrets/diffview.nvim",
        config = function()
            require("diffview").setup({})
            vim.keymap.set("n", "<leader>gv", "<cmd>DiffviewOpen<CR>", {})
            vim.keymap.set("n", "<leader>gV", "<cmd>DiffviewClose<CR>", {})
            vim.keymap.set("n", "<leader>gH", "<cmd>DiffviewFileHistory %<CR>", {})
        end,
    },
}
