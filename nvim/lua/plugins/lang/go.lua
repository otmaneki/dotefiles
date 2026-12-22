-- Go language pack.
--
--   gopls settings        after/lsp/gopls.lua
--   Go-only keymaps       after/ftplugin/go.lua
--   helpers they call     lua/util/go.lua
--   linter rules          golangci.yml (next to init.lua)

return {
    -- Parsers. Go keeps Neovim's own indent script, which handles gofmt-style tabs well.
    {
        "nvim-treesitter/nvim-treesitter",
        opts = {
            ensure_installed = { "go", "gomod", "gosum", "gowork" },
            no_indent = { "go" },
        },
    },

    -- Language server
    { "neovim/nvim-lspconfig", opts = { servers = { "gopls" } } },

    -- Debugger, linter and test runner binaries
    { "mason-org/mason.nvim", opts = { ensure_installed = { "delve", "golangci-lint", "gotestsum" } } },

    -- On save: organise imports, then format with gopls (gofumpt)
    {
        "stevearc/conform.nvim",
        opts = {
            autoformat = { "go" },
            code_actions_on_save = { go = { "source.organizeImports" } },
        },
    },

    -- golangci-lint always uses golangci.yml from this config, whatever a
    -- project ships, so the checks are a property of the editor, not the repo.
    {
        "mfussenegger/nvim-lint",
        opts = {
            linters_by_ft = { go = { "golangcilint" } },
            linters = {
                golangcilint = function(linter)
                    -- the last argument is the path to lint; flags go before it
                    table.insert(linter.args, #linter.args, "--config=" .. require("util.go").golangci_config)
                end,
            },
        },
    },

    -- :GoTagAdd, :GoTestAdd, :GoIfErr, :GoImpl, :GoCmt, ...
    {
        "olexsmir/gopher.nvim",
        ft = { "go", "gomod" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        build = function()
            vim.cmd.GoInstallDeps()
        end,
        opts = {},
    },

    -- Pick an interface to implement (<leader>im)
    {
        "edolphin-ydf/goimpl.nvim",
        lazy = true,
        dependencies = { "nvim-telescope/telescope.nvim", "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("telescope").load_extension("goimpl")
        end,
    },

    -- :GoDoc, browse package documentation (<leader>cd for the symbol under the cursor)
    {
        "fredrikaverpil/godoc.nvim",
        version = "*",
        cmd = "GoDoc",
        dependencies = { "nvim-telescope/telescope.nvim" },
        build = "go install github.com/lotusirous/gostdsym/stdsym@latest", -- enables symbol search
        opts = {
            picker = { type = "telescope" },
        },
    },

    -- Tests
    {
        "nvim-neotest/neotest",
        dependencies = {
            { "fredrikaverpil/neotest-golang", version = "*", dependencies = { "leoluz/nvim-dap-go" } },
        },
        -- A function: it runs when neotest loads, once Mason's tools are on the PATH.
        opts = function(_, opts)
            opts.adapters = opts.adapters or {}
            opts.adapters["neotest-golang"] = {
                -- gotestsum reads results from a file instead of scraping stdout
                runner = vim.fn.executable("gotestsum") == 1 and "gotestsum" or "go",
                go_test_args = function()
                    return {
                        "-v",
                        "-race",
                        "-count=1",
                        "-timeout=60s",
                        "-coverprofile=" .. vim.fn.getcwd() .. "/coverage.out",
                    }
                end,
            }
        end,
    },

    -- Names for the Go-only key groups in the which-key popup
    {
        "folke/which-key.nvim",
        opts = {
            spec = {
                { "<leader>i", group = "implement (Go)" },
                { "<leader>l", group = "lint (Go)" },
            },
        },
    },

    -- Debugging through delve
    { "leoluz/nvim-dap-go", lazy = true, opts = {} },
    { "mfussenegger/nvim-dap", dependencies = { "leoluz/nvim-dap-go" } },
}
