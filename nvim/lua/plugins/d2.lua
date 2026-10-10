return {
    {
        "d2lang/d2-vim",
        ft = { "d2" },
    },
    {
        -- Tree-sitter grammar + queries for d2. Registers the "d2" parser with
        -- nvim-treesitter (main branch) and highlights *.d2 buffers. See:
        -- https://github.com/ravsii/tree-sitter-d2
        "ravsii/tree-sitter-d2",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        ft = { "d2" },
        version = "*", -- latest git tag instead of main
        build = "make nvim-install",
    },
}
