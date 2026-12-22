-- Telescope picker over the local Docker images. <CR> runs the selected image
-- interactively in a terminal buffer.
--
-- TODO: the same for Kubernetes (dev3 and my own setup).

local M = {}

---Name to pass to `docker run`: "repo:tag", or the image ID for untagged images.
---@param image table one line of `docker images --format json`, decoded
---@return string
local function reference(image)
    if image.Repository == "<none>" or image.Tag == "<none>" then
        return image.ID
    end
    return image.Repository .. ":" .. image.Tag
end

---@param opts? table Telescope picker options
function M.images(opts)
    opts = opts or {}

    local pickers = require("telescope.pickers")
    local finders = require("telescope.finders")
    local previewers = require("telescope.previewers")
    local preview_utils = require("telescope.previewers.utils")
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    local conf = require("telescope.config").values

    pickers
        .new(opts, {
            prompt_title = "Docker images",
            finder = finders.new_async_job({
                command_generator = function()
                    return { "docker", "images", "--format", "json" }
                end,
                entry_maker = function(line)
                    local ok, image = pcall(vim.json.decode, line)
                    if not ok or type(image) ~= "table" then
                        return nil
                    end
                    local ref = reference(image)
                    return {
                        value = image,
                        display = ref,
                        ordinal = ("%s:%s %s"):format(image.Repository, image.Tag, image.ID),
                    }
                end,
            }),
            sorter = conf.generic_sorter(opts),
            previewer = previewers.new_buffer_previewer({
                title = "Image details",
                define_preview = function(self, entry)
                    local lines = { "# " .. reference(entry.value), "", "```lua" }
                    vim.list_extend(lines, vim.split(vim.inspect(entry.value), "\n"))
                    lines[#lines + 1] = "```"
                    vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
                    preview_utils.highlighter(self.state.bufnr, "markdown")
                end,
            }),
            attach_mappings = function(prompt_bufnr)
                actions.select_default:replace(function()
                    local selection = action_state.get_selected_entry()
                    actions.close(prompt_bufnr)
                    if selection then
                        vim.cmd.edit(vim.fn.fnameescape("term://docker run -it " .. reference(selection.value)))
                    end
                end)
                return true
            end,
        })
        :find()
end

return M
