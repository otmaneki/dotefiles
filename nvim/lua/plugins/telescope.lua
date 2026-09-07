return {
	{
		"nvim-telescope/telescope-ui-select.nvim",
		config = function() end,
	},
	{
		"nvim-telescope/telescope-live-grep-args.nvim",
		version = "^1.0.0",
	},
	{
		"nvim-telescope/telescope.nvim",
		tag = "0.1.5",
		dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope-live-grep-args.nvim" },

		config = function()
			require("telescope").setup({
				defaults = {
					preview = {
						-- nvim-treesitter's `main` branch dropped the old
						-- `nvim-treesitter.configs`/`ft_to_lang` API that this
						-- telescope version's previewer relies on for treesitter
						-- highlighting; fall back to regex-based highlighting.
						treesitter = false,
					},
				},
				extensions = {
					["ui-select"] = {
						require("telescope.themes").get_dropdown({}),
					},
					live_grep_args = {
						auto_quoting = true,
						mappings = {
							i = {
								["<C-k>"] = require("telescope-live-grep-args.actions").quote_prompt(),
								["<C-i>"] = require("telescope-live-grep-args.actions").quote_prompt({ postfix = " --iglob " }),
							},
						},
					},
					import = {
						-- Add imports to the top of the file keeping the cursor in place
						insert_at_top = true,
						-- Support additional languages
						custom_languages = {
							{
								-- The regex pattern for the import statement
								regex = [[^(?:import(?:[\"'\s]*([\w*{}\n, ]+)from\s*)?[\"'\s](.*?)[\"'\s].*)]],
								-- The Vim filetypes
								filetypes = { "typescript", "typescriptreact", "javascript", "react" },
								-- The filetypes that ripgrep supports (find these via `rg --type-list`)
								extensions = { "js", "ts" },
							},
						},
					},
				},
			})
			local builtin = require("telescope.builtin")
			vim.keymap.set("n", "<leader>ff", builtin.find_files, {})
			vim.keymap.set("n", "<leader>fb", builtin.buffers, {})
			vim.keymap.set("n", "<leader>fw", function()
				require("telescope").extensions.live_grep_args.live_grep_args()
			end, {})
			vim.keymap.set("n", "<leader>fq", builtin.quickfix, {})
			vim.keymap.set("n", "<leader>fh", builtin.man_pages, {})
			vim.keymap.set("n", "<leader>fc", builtin.colorscheme, {})
			vim.keymap.set("n", "<leader>s", builtin.spell_suggest, {})
			vim.keymap.set("n", "<leader>fm", builtin.marks, {})
			vim.keymap.set("n", "<leader>mp", builtin.man_pages, {})
			vim.keymap.set("n", "<leader>ga", builtin.git_status, {})
			vim.keymap.set("n", "<leader>gb", builtin.git_branches, {})
			vim.keymap.set("n", "<leader>gh", builtin.git_bcommits, {})

			require("telescope").load_extension("ui-select")
			require("telescope").load_extension("live_grep_args")
		end,
	},
	{
		"piersolenski/telescope-import.nvim",
		dependencies = "nvim-telescope/telescope.nvim",
		config = function()
			require("telescope").load_extension("import")
		end,
	},
}
