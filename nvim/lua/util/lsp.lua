-- LSP helpers.

local M = {}

---Whether `client` may offer a code action of one of `kinds`. Servers that do
---not advertise their kinds are asked anyway.
---@param client vim.lsp.Client
---@param kinds string[]
local function offers(client, kinds)
    local provider = client.server_capabilities.codeActionProvider
    if type(provider) ~= "table" or type(provider.codeActionKinds) ~= "table" then
        return true
    end
    for _, kind in ipairs(kinds) do
        for _, offered in ipairs(provider.codeActionKinds) do
            -- "source.organizeImports" matches "source" and "source.organizeImports.x"
            if offered == kind or vim.startswith(kind, offered .. ".") or vim.startswith(offered, kind .. ".") then
                return true
            end
        end
    end
    return false
end

---Apply every code action of the given kinds to the whole buffer and wait for
---the result, e.g. `{ "source.organizeImports" }`. Meant for use right before
---a buffer is written.
---@param bufnr integer
---@param kinds string[]
---@param timeout_ms? integer per request, default 1000
function M.apply_code_actions(bufnr, kinds, timeout_ms)
    timeout_ms = timeout_ms or 1000
    local line_count = vim.api.nvim_buf_line_count(bufnr)
    local last_line = vim.api.nvim_buf_get_lines(bufnr, -2, -1, false)[1] or ""

    for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/codeAction" })) do
        if offers(client, kinds) then
            local params = {
                textDocument = vim.lsp.util.make_text_document_params(bufnr),
                range = {
                    start = { line = 0, character = 0 },
                    ["end"] = {
                        line = line_count - 1,
                        character = vim.str_utfindex(last_line, client.offset_encoding),
                    },
                },
                context = { only = kinds, diagnostics = {} },
            }
            local response = client:request_sync("textDocument/codeAction", params, timeout_ms, bufnr)
            local actions = response and response.result
            for _, action in ipairs(type(actions) == "table" and actions or {}) do
                -- Servers may send the edit only once the action is resolved.
                if type(action.edit) ~= "table" and client:supports_method("codeAction/resolve", bufnr) then
                    local resolved = client:request_sync("codeAction/resolve", action, timeout_ms, bufnr)
                    if resolved and type(resolved.result) == "table" then
                        action = resolved.result
                    end
                end
                if type(action.edit) == "table" then
                    vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
                end
            end
        end
    end
end

return M
