-- Rust language pack. rustaceanvim runs rust-analyzer itself, so the server is
-- configured here (not in after/lsp/) and is not in the `servers` list of lsp.lua.

return {
    { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "rust", "toml" } } },

    -- rust-analyzer and the codelldb debugger
    { "mason-org/mason.nvim", opts = { ensure_installed = { "rust-analyzer", "codelldb" } } },

    {
        "mrcjkb/rustaceanvim",
        version = "^9",
        lazy = false, -- the plugin lazy-loads itself on Rust files
        init = function()
            -- A function, so it is evaluated when the first Rust file opens
            -- (Mason has put codelldb on the PATH by then).
            vim.g.rustaceanvim = function()
                local config = {
                    server = {
                        on_attach = function(_, bufnr)
                            local function map(lhs, rhs, desc)
                                vim.keymap.set("n", lhs, rhs, { buf = bufnr, desc = desc })
                            end
                            map("<leader>cR", function()
                                vim.cmd.RustLsp("codeAction")
                            end, "Code action (Rust, grouped)")
                            map("<leader>dd", function()
                                vim.cmd.RustLsp("debuggables")
                            end, "Debug a Rust target")
                        end,
                        default_settings = {
                            ["rust-analyzer"] = {
                                cargo = {
                                    allFeatures = true,
                                    buildScripts = { enable = true },
                                },
                                checkOnSave = true,
                                diagnostics = { enable = true },
                                procMacro = { enable = true },
                            },
                        },
                    },
                }

                local codelldb = vim.fn.exepath("codelldb")
                if codelldb ~= "" then
                    local ext = vim.uv.os_uname().sysname == "Linux" and ".so" or ".dylib"
                    local liblldb = vim.fn.expand("$MASON/opt/lldb/lib/liblldb" .. ext)
                    config.dap = {
                        adapter = require("rustaceanvim.config").get_codelldb_adapter(codelldb, liblldb),
                    }
                end
                return config
            end
        end,
    },

    -- Versions, features and docs for dependencies in Cargo.toml
    {
        "Saecki/crates.nvim",
        event = "BufRead Cargo.toml",
        opts = {
            completion = { crates = { enabled = true } },
            lsp = { enabled = true, actions = true, completion = true, hover = true },
        },
    },

    -- Tests
    {
        "nvim-neotest/neotest",
        opts = {
            adapters = { ["rustaceanvim.neotest"] = {} },
        },
    },
}
