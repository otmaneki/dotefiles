return {
	{
		"williamboman/mason.nvim",
		config = function()
			require("mason").setup()
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"lua_ls",
					"clangd",
					"bashls",
                    "buf_ls",
					"dockerls",
					"elixirls",
					"emmet_language_server",
					"emmet_ls",
					"golangci_lint_ls",
					"gopls",
					"grammarly",
					"html",
					"jsonls",
					"ts_ls",
					"jsonnet_ls",
					"jqls",
					"pyright",
					"sqlls",
					"terraformls",
					"rust_analyzer",
				},
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		lazy = false,
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()
			local lspconfig = require("lspconfig")
			lspconfig.lua_ls.setup({
				capabilities = capabilities,
			})
            lspconfig.buf_ls.setup({
                capabilities = capabilities,
            })
			lspconfig.ts_ls.setup({
				capabilities = capabilities,
			})
			lspconfig.gopls.setup({
				capabilities = capabilities,
                settings = {
                    gopls = {
                        buildFlags = {"-tags=requires_docker"}
                    }
                }
			})
			lspconfig.clangd.setup({
				capabilities = capabilities,
			})
			lspconfig.golangci_lint_ls.setup({
				capabilities = capabilities,
			})
			lspconfig.rust_analyzer.setup({})
			lspconfig.terraformls.setup({})
			lspconfig.elixirls.setup({})
			lspconfig.dockerls.setup({})
			lspconfig.grammarly.setup({})

			vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
			vim.keymap.set("n", "gd", vim.lsp.buf.definition, {})
			vim.keymap.set("n", "<leader>fr", vim.lsp.buf.references, {})
			vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, {})
			vim.keymap.set("n", "gi", vim.lsp.buf.signature_help, {})
			vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, {})
			vim.keymap.set("n", "[d", "<cmd>lua vim.lsp.diagnostic.goto_prev()<CR>", {})
			vim.keymap.set("n", "]d", "<cmd>lua vim.lsp.diagnostic.goto_next()<CR>", {})
            vim.keymap.set("n", "<leader>D", "<cmd>vim.lsp.buf.type_definition()<CR>", {})
            vim.keymap.set("n", "<C-k>", "<cmd>lua vim.lsp.buf.signature_help()<CR>", {})
		end,
	},
}
