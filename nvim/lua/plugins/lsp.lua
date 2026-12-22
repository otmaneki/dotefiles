-- Language servers.
--
-- Add a server:  put its name in `servers` below (or in a language pack).
--                Mason installs it and it is enabled for its filetypes.
-- Configure one: create after/lsp/<name>.lua returning a table of overrides,
--                e.g. after/lsp/gopls.lua. That is Neovim's own mechanism
--                (:help lsp-config), merged over nvim-lspconfig's defaults.
-- Inspect:       :checkhealth vim.lsp   and   :lsp restart
--
-- Besides the keymaps below, Neovim ships defaults: K hover, grn rename,
-- gra code action, grr references, gri implementation, grt type definition,
-- gO document symbols, [d / ]d diagnostics, <C-s> signature help (insert mode).

return {
    -- Installs language servers and other external tools into Neovim's data
    -- directory (:Mason to browse). `ensure_installed` takes Mason package names
    -- of tools that are not language servers: formatters, linters, debuggers.
    -- A tool already on your PATH (Homebrew, go install, ...) is left alone.
    {
        "mason-org/mason.nvim",
        build = ":MasonUpdate",
        cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUpdate", "MasonLog" },
        opts_extend = { "ensure_installed" },
        opts = {
            ensure_installed = { "stylua", "prettier" },
        },
        config = function(_, opts)
            require("mason").setup(opts)

            if #vim.api.nvim_list_uis() == 0 then
                return -- headless: an install would be cut short when Neovim exits
            end

            local function on_path(pkg)
                for bin in pairs(pkg.spec.bin or {}) do
                    if vim.fn.executable(bin) == 1 then
                        return true
                    end
                end
                return false
            end

            local registry = require("mason-registry")
            registry.refresh(vim.schedule_wrap(function()
                for _, name in ipairs(opts.ensure_installed) do
                    local ok, pkg = pcall(registry.get_package, name)
                    if not ok then
                        vim.notify(("Mason: unknown package %q in ensure_installed"):format(name), vim.log.levels.WARN)
                    elseif not (pkg:is_installed() or pkg:is_installing() or on_path(pkg)) then
                        vim.notify("Mason: installing " .. name)
                        pkg:install()
                    end
                end
            end))
        end,
    },

    {
        "neovim/nvim-lspconfig", -- default cmd / filetypes / root markers for every server
        lazy = false,
        dependencies = {
            "mason-org/mason.nvim",
            "mason-org/mason-lspconfig.nvim",
            "saghen/blink.cmp", -- registers its completion capabilities for all servers
        },
        opts_extend = { "servers" },
        opts = {
            -- nvim-lspconfig names (:help lspconfig-all)
            servers = {
                "bashls",
                "buf_ls",
                "clangd",
                "dockerls",
                "elixirls",
                "emmet_language_server",
                "html",
                "jqls",
                "jsonls",
                "jsonnet_ls",
                "lua_ls",
                "marksman",
                "pyright",
                "sqlls",
                "terraformls",
                "ts_ls",
                "zls",
            },
            codelens = true, -- show code lenses (run test, go generate, ...); <leader>cl runs one
            inlay_hints = false, -- show inline type / parameter hints; <leader>uh toggles
        },
        config = function(_, opts)
            require("mason-lspconfig").setup({
                ensure_installed = opts.servers,
                automatic_enable = false, -- only the servers listed above run
            })
            vim.lsp.enable(opts.servers)

            vim.lsp.codelens.enable(opts.codelens)
            vim.lsp.inlay_hint.enable(opts.inlay_hints)

            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("user_lsp_keymaps", { clear = true }),
                callback = function(args)
                    local function map(mode, lhs, rhs, desc)
                        vim.keymap.set(mode, lhs, rhs, { buf = args.buf, desc = desc })
                    end

                    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
                    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
                    map("n", "<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
                    map("n", "<leader>fr", vim.lsp.buf.references, "References")
                    map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
                    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
                    map("n", "<leader>cl", vim.lsp.codelens.run, "Run code lens on this line")
                    map("n", "gi", vim.lsp.buf.signature_help, "Signature help")
                    map("n", "<C-k>", vim.lsp.buf.signature_help, "Signature help")
                end,
            })
        end,
    },

    -- Completion and types for the Neovim Lua API while editing this config
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
            },
        },
    },
}
