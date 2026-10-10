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
					"html",
					"jsonls",
					"ts_ls",
					"jsonnet_ls",
					"jqls",
					"marksman",
					"pyright",
					"sqlls",
					"terraformls",
					"rust_analyzer", -- binary only; LSP client itself is managed by rustaceanvim
					"zls",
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
						-- Without this, files behind a build tag (e.g. //go:build
						-- integration) are invisible to gopls: no diagnostics, no
						-- completion, no go-to-definition, since the default build
						-- excludes them. Add more tags here comma-separated if
						-- other projects use different ones (e.g. "-tags=integration,e2e").
						buildFlags = { "-tags=integration" },
						gofumpt = true,
						staticcheck = true,
						codelenses = {
							gc_details = false,
							generate = true,
							regenerate_cgo = true,
							run_govulncheck = true,
							test = true,
							tidy = true,
							upgrade_dependency = true,
							vendor = true,
						},
						hints = {
							assignVariableTypes = true,
							compositeLiteralFields = true,
							compositeLiteralTypes = true,
							constantValues = true,
							functionTypeParameters = true,
							parameterNames = true,
							rangeVariableTypes = true,
						},
						analyses = {
							nilness = true,
							unusedparams = true,
							unusedwrite = true,
							useany = true,
						},
						usePlaceholders = true,
						completeUnimported = true,
						directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
					},
				},
			})

			-- rust_analyzer is intentionally excluded here: rustaceanvim (lua/plugins/rust.lua)
			-- manages its own LSP client for *.rs buffers.
			vim.lsp.enable({
				"lua_ls",
				"buf_ls",
				"ts_ls",
				"gopls",
				"clangd",
				"terraformls",
				"elixirls",
				"dockerls",
				"marksman",
				"zls",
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

			-- gopls's codelenses (run test, go generate, mod tidy, govulncheck,
			-- upgrade dependency) are configured above but were never rendered:
			-- this turns rendering on (self-refreshing, like inlay hints) and
			-- binds a key to execute the one under the cursor.
			vim.lsp.codelens.enable(true)
			vim.keymap.set("n", "<leader>cl", vim.lsp.codelens.run, { desc = "Run codelens under cursor" })

			-- gopls.implement_interface and gopls.modify_tags exist server-side
			-- but aren't offered as plain code actions: implement_interface needs
			-- an answer to its "interface" form field, and both need hand-built
			-- executeCommand args rather than a codeAction request.
			local function gopls_client(bufnr)
				return vim.lsp.get_clients({ bufnr = bufnr, name = "gopls" })[1]
			end

			vim.keymap.set("n", "<leader>ii", function()
				if vim.bo.filetype ~= "go" then
					return
				end
				local bufnr = vim.api.nvim_get_current_buf()
				local client = gopls_client(bufnr)
				if not client then
					vim.notify("gopls not attached", vim.log.levels.ERROR)
					return
				end
				vim.ui.input({ prompt = "Implement interface (pkg.Name, e.g. io.Reader): " }, function(iface)
					if not iface or iface == "" then
						return
					end
					local pos_params = vim.lsp.util.make_position_params(0, client.offset_encoding)
					local loc = {
						uri = pos_params.textDocument.uri,
						range = { start = pos_params.position, ["end"] = pos_params.position },
					}
					client:request("workspace/executeCommand", {
						command = "gopls.implement_interface",
						arguments = { { Location = loc, Interface = iface } },
						formAnswers = { { id = "interface", value = iface } },
					}, function(err)
						if err then
							vim.notify("implement_interface: " .. err.message, vim.log.levels.ERROR)
						end
					end, bufnr)
				end)
			end, { desc = "Implement interface on type under cursor" })

			local function modify_tags(use_visual)
				if vim.bo.filetype ~= "go" then
					return
				end
				local bufnr = vim.api.nvim_get_current_buf()
				local client = gopls_client(bufnr)
				if not client then
					vim.notify("gopls not attached", vim.log.levels.ERROR)
					return
				end
				local range
				if use_visual then
					-- Still in Visual mode here (Lua-function mappings don't
					-- exit it first), so '< / '> aren't set yet; read the live
					-- selection via the "v" and "." positions instead.
					local v, dot = vim.fn.getpos("v"), vim.fn.getpos(".")
					local start_line, end_line = v[2], dot[2]
					if start_line > end_line then
						start_line, end_line = end_line, start_line
					end
					vim.cmd("normal! \27") -- leave Visual mode before prompting
					range = {
						start = { line = start_line - 1, character = 0 },
						["end"] = { line = end_line - 1, character = #(vim.fn.getbufline(bufnr, end_line)[1] or "") },
					}
				else
					local line = vim.api.nvim_win_get_cursor(0)[1] - 1
					range = {
						start = { line = line, character = 0 },
						["end"] = { line = line, character = #vim.api.nvim_get_current_line() },
					}
				end
				vim.ui.input({ prompt = "Add tags (e.g. json,yaml), empty to skip: " }, function(add)
					add = add or ""
					vim.ui.input({ prompt = "Remove tags, empty to skip: " }, function(remove)
						remove = remove or ""
						if add == "" and remove == "" then
							return
						end
						vim.ui.input({ prompt = "Transform (empty for default, or snakecase/camelcase/pascalcase): " }, function(transform)
							local cmd_args = { URI = vim.uri_from_bufnr(bufnr), Range = range }
							if add ~= "" then
								cmd_args.Add = add
							end
							if remove ~= "" then
								cmd_args.Remove = remove
							end
							if transform and transform ~= "" then
								cmd_args.Transform = transform
							end
							client:request("workspace/executeCommand", {
								command = "gopls.modify_tags",
								arguments = { cmd_args },
							}, function(err)
								if err then
									vim.notify("modify_tags: " .. err.message, vim.log.levels.ERROR)
								end
							end, bufnr)
						end)
					end)
				end)
			end

			vim.keymap.set("n", "<leader>mt", function() modify_tags(false) end, { desc = "Add/remove struct tags (current line)" })
			vim.keymap.set("x", "<leader>mt", function() modify_tags(true) end, { desc = "Add/remove struct tags (selection)" })

			vim.api.nvim_create_autocmd("BufWritePre", {
				pattern = "*.go",
				callback = function(args)
					local params = vim.lsp.util.make_range_params(nil, "utf-16")
					params.context = { only = { "source.organizeImports" } }
					local result = vim.lsp.buf_request_sync(args.buf, "textDocument/codeAction", params, 1000)
					for _, res in pairs(result or {}) do
						for _, action in pairs(res.result or {}) do
							if action.edit then
								vim.lsp.util.apply_workspace_edit(action.edit, "utf-16")
							end
						end
					end
					vim.lsp.buf.format({ bufnr = args.buf, async = false })
				end,
			})

			vim.api.nvim_create_autocmd("BufWritePre", {
				pattern = "*.zig",
				callback = function(args)
					vim.lsp.buf.format({ bufnr = args.buf, async = false })
				end,
			})
		end,
	},
}
