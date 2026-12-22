-- Markdown and MDX. The marksman language server is listed in lsp.lua.

return {
    {
        "nvim-treesitter/nvim-treesitter",
        opts = { ensure_installed = { "markdown", "markdown_inline" } },
    },

    -- Render headings, tables, code blocks and checkboxes in the buffer
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = "markdown",
        dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
        opts = {},
    },

    -- Live preview in the browser
    {
        "iamcco/markdown-preview.nvim",
        cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
        build = function()
            require("lazy").load({ plugins = { "markdown-preview.nvim" } })
            vim.fn["mkdp#util#install"]()
        end,
        keys = {
            { "<leader>cp", "<cmd>MarkdownPreviewToggle<CR>", ft = "markdown", desc = "Markdown preview in browser" },
        },
        config = function()
            vim.cmd("doautocmd FileType") -- the plugin defines its commands per buffer on FileType
        end,
    },

    -- .mdx files: detected as their own filetype, highlighted as markdown
    { "davidmh/mdx.nvim", dependencies = { "nvim-treesitter/nvim-treesitter" } },
}
