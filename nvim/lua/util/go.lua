-- Go helpers behind the keymaps in after/ftplugin/go.lua.

local M = {}

---golangci-lint configuration used for every project (see lua/plugins/lang/go.lua).
M.golangci_config = vim.fn.stdpath("config") .. "/golangci.yml"

---@param bufnr integer
---@return vim.lsp.Client?
local function gopls(bufnr)
    local client = vim.lsp.get_clients({ bufnr = bufnr, name = "gopls" })[1]
    if not client then
        vim.notify("gopls is not attached to this buffer", vim.log.levels.ERROR)
    end
    return client
end

---Run a gopls command and report a failure.
---@param client vim.lsp.Client
---@param bufnr integer
---@param params table workspace/executeCommand params
local function execute(client, bufnr, params)
    client:request("workspace/executeCommand", params, function(err)
        if err then
            vim.notify(("%s: %s"):format(params.command, err.message), vim.log.levels.ERROR)
        end
    end, bufnr)
end

---The "pkg.Symbol" pair under the cursor (e.g. "io.Reader"), or the bare word.
---@return string
local function symbol_under_cursor()
    local line = vim.api.nvim_get_current_line()
    local col = vim.api.nvim_win_get_cursor(0)[2] + 1
    local init = 1
    while true do
        local s, e = line:find("[%w_]+%.[%w_]+", init)
        if not s then
            break
        end
        if col >= s and col <= e then
            return line:sub(s, e)
        end
        init = e + 1
    end
    return vim.fn.expand("<cword>")
end

---Open the Go documentation of the symbol under the cursor in a split.
---`q` or <Esc> closes it (godoc.nvim maps both to :close, hence the split).
function M.doc_under_cursor()
    local symbol = symbol_under_cursor()
    vim.cmd.split()
    vim.cmd("GoDoc " .. symbol)
end

---Generate the methods of an interface on the type under the cursor.
---
---gopls implements this but does not offer it as a plain code action: the
---command needs the interface name, which is asked for here.
function M.implement_interface()
    local bufnr = vim.api.nvim_get_current_buf()
    local client = gopls(bufnr)
    if not client then
        return
    end
    vim.ui.input({ prompt = "Implement interface (pkg.Name, e.g. io.Reader): " }, function(iface)
        if not iface or iface == "" then
            return
        end
        local position = vim.lsp.util.make_position_params(0, client.offset_encoding)
        execute(client, bufnr, {
            command = "gopls.implement_interface",
            arguments = {
                {
                    Location = {
                        uri = position.textDocument.uri,
                        range = { start = position.position, ["end"] = position.position },
                    },
                    Interface = iface,
                },
            },
            formAnswers = { { id = "interface", value = iface } },
        })
    end)
end

---Add or remove struct tags on the current line, or on the visual selection.
---@param visual boolean called from a Visual-mode mapping
function M.modify_tags(visual)
    local bufnr = vim.api.nvim_get_current_buf()
    local client = gopls(bufnr)
    if not client then
        return
    end

    local first, last = vim.fn.line("."), vim.fn.line(".")
    if visual then
        -- A Lua mapping runs while still in Visual mode, so '< and '> are not
        -- set yet: read the live selection instead, then leave Visual mode.
        first, last = vim.fn.line("v"), vim.fn.line(".")
        if first > last then
            first, last = last, first
        end
        vim.cmd("normal! \27")
    end
    local last_text = vim.api.nvim_buf_get_lines(bufnr, last - 1, last, false)[1] or ""
    local range = {
        start = { line = first - 1, character = 0 },
        ["end"] = { line = last - 1, character = #last_text },
    }

    vim.ui.input({ prompt = "Add tags (e.g. json,yaml), empty to skip: " }, function(add)
        add = add or ""
        vim.ui.input({ prompt = "Remove tags, empty to skip: " }, function(remove)
            remove = remove or ""
            if add == "" and remove == "" then
                return
            end
            vim.ui.input({ prompt = "Transform (empty, or snakecase/camelcase/pascalcase): " }, function(transform)
                local args = { URI = vim.uri.from_buf(bufnr), Range = range }
                if add ~= "" then
                    args.Add = add
                end
                if remove ~= "" then
                    args.Remove = remove
                end
                if transform and transform ~= "" then
                    args.Transform = transform
                end
                execute(client, bufnr, { command = "gopls.modify_tags", arguments = { args } })
            end)
        end)
    end)
end

---Apply golangci-lint's own fixes (struct field alignment, gofumpt/goimports,
---anything with a suggested fix) to the current file, then reload it.
function M.lint_fix()
    local bufnr = vim.api.nvim_get_current_buf()
    vim.cmd("silent write")
    local file = vim.api.nvim_buf_get_name(bufnr)
    vim.system(
        { "golangci-lint", "run", "--fix", "--config=" .. M.golangci_config, file },
        { text = true },
        vim.schedule_wrap(function()
            if vim.api.nvim_buf_is_valid(bufnr) then
                vim.api.nvim_buf_call(bufnr, function()
                    vim.cmd("edit!")
                end)
            end
            require("lint").try_lint()
            vim.notify("golangci-lint --fix applied")
        end)
    )
end

return M
