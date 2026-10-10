return {
    {
        "Saecki/crates.nvim",
        event = { "BufRead Cargo.toml" },
        opts = {
            completion = {
                crates = { enabled = true },
            },
            lsp = {
                enabled = true,
                actions = true,
                completion = true,
                hover = true,
            },
        },
    },
    {
        "mrcjkb/rustaceanvim",
        version = "^6",
        ft = { "rust" },
        config = function()
            local codelldb = vim.fn.exepath("codelldb")
            local ext = vim.uv.os_uname().sysname == "Linux" and ".so" or ".dylib"
            local liblldb = vim.fn.expand("$MASON/opt/lldb/lib/liblldb" .. ext)

            vim.g.rustaceanvim = {
                server = {
                    on_attach = function(_, bufnr)
                        vim.keymap.set("n", "<leader>cR", function()
                            vim.cmd.RustLsp("codeAction")
                        end, { buffer = bufnr, desc = "Code Action (Rust)" })
                        vim.keymap.set("n", "<leader>dr", function()
                            vim.cmd.RustLsp("debuggables")
                        end, { buffer = bufnr, desc = "[d]ebug [r]unnables (Rust)" })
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
                dap = codelldb ~= "" and {
                    adapter = require("rustaceanvim.config").get_codelldb_adapter(codelldb, liblldb),
                } or nil,
            }

            if vim.fn.executable("rust-analyzer") == 0 then
                vim.notify("rustaceanvim: rust-analyzer not found in PATH (run :MasonInstall rust-analyzer)", vim.log.levels.WARN)
            end
            if codelldb == "" then
                vim.notify("rustaceanvim: codelldb not found, Rust debugging disabled (run :MasonInstall codelldb)", vim.log.levels.WARN)
            end
        end,
    },
}
