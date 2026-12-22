-- D2 diagrams (https://d2lang.com).

return {
    -- Filetype detection, :D2 commands
    { "d2lang/d2-vim", ft = "d2" },

    -- Treesitter grammar and queries. The grammar is compiled from this
    -- plugin's checkout, so the parser is (re)built whenever it updates.
    {
        "ravsii/tree-sitter-d2",
        version = "*",
        ft = "d2",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        build = { "make nvim-install", ":TSInstall d2" },
    },
}
