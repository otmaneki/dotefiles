local pickers = require("telescope.pickers")
local config = require("telescope.config").values
local finders = require("telescope.finders")
local previewers = require("telescope.previewers")
local utils = require("telescope.previewers.utils")
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")

local log = require("plenary.log"):new()
log.level = "debug"

local M = {}

M.show_docker_images = function(opts)
	pickers
		.new(opts, {
			finder = finders.new_async_job({
				command_generator = function()
					-- TODO: Now let's do this with K8S and do something for dev3 and my own setup
					return {
						"docker",
						"images",
						"--format",
						"json",
					}
				end,

				entry_maker = function(entry)
					log.debug(entry)
					local parsed = vim.json.decode(entry)
					log.debug(parsed)
					if parsed then
						return {
							value = parsed,
							display = parsed.Repository,
							ordinal = parsed.ID .. ":" .. parsed.Tag,
						}
					end
				end,
			}),

			sorter = config.generic_sorter(opts),

			previewer = previewers.new_buffer_previewer({
				title = "Docker image Details",
				define_preview = function(self, entry)
					vim.api.nvim_buf_set_lines(
						self.state.bufnr,
						0,
						0,
						true,
						vim.iter({
							"# " .. entry.value.Repository,
							"",
							"```lua",
							vim.split(vim.inspect(entry.value), "\n"),
							"```",
						}):flatten():totable()
					)
					utils.highlighter(self.state.bufnr, "markdown")
				end,
			}),
			attach_mappings = function(prompt_bufnr)
				actions.select_default:replace(function()
					local selection = action_state.get_selected_entry()
					actions.close(prompt_bufnr)
					log.debug("Selected", selection)

					local command = {
						"edit",
						"term://docker",
						"run",
						"-it",
						selection.value.Repository,
					}

                    log.debug("Lets fucking gooo: ", command)
                    vim.cmd(vim.fn.join(command, " "))
				end)
				return true
			end,
		})
		:find()
end

M.show_docker_images()

return M
