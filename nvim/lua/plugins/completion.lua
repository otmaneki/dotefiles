-- Completion menu (LSP, paths, snippets, words from open buffers) and the
-- signature popup shown while typing a call.
--
--   <CR> accept       <C-n>/<C-p> or arrows select    <C-e> close
--   <C-Space> open menu / docs       <C-b>/<C-f> scroll docs
--   <Tab>/<S-Tab> next / previous snippet placeholder
--   <C-k> toggle signature help

return {
    {
        "saghen/blink.cmp",
        version = "1.*", -- release tags ship a prebuilt fuzzy matcher
        dependencies = { "rafamadriz/friendly-snippets" },
        opts_extend = { "sources.default" },
        opts = {
            keymap = { preset = "enter" },
            completion = {
                documentation = { auto_show = true, auto_show_delay_ms = 200 },
            },
            signature = { enabled = true },
            sources = {
                default = { "lsp", "path", "snippets", "buffer" },
                per_filetype = {
                    lua = { inherit_defaults = true, "lazydev" },
                },
                providers = {
                    -- module names in require() while editing this config
                    lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
                },
            },
        },
    },
}
