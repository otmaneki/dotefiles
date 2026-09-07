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
				automatic_enable = false,
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		lazy = false,
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			vim.lsp.config("*", { capabilities = capabilities })
			vim.lsp.config("gopls", {
				settings = {
					gopls = {
						buildFlags = { "-tags=requires_docker" },
					},
				},
			})

			vim.lsp.enable({
				"lua_ls",
				"buf_ls",
				"ts_ls",
				"gopls",
				"clangd",
				"golangci_lint_ls",
				"rust_analyzer",
				"terraformls",
				"elixirls",
				"dockerls",
				"grammarly",
			})

			vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
			vim.keymap.set("n", "gd", vim.lsp.buf.definition, {})
			vim.keymap.set("n", "<leader>fr", vim.lsp.buf.references, {})
			vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, {})
			vim.keymap.set("n", "gi", vim.lsp.buf.signature_help, {})
			vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, {})
			vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, {})
			vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, {})
			vim.keymap.set("n", "<leader>D", vim.lsp.buf.type_definition, {})
			vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, {})
		end,
	},
}
