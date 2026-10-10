return {
    {
        "mfussenegger/nvim-lint",
        event = { "BufWritePost", "BufReadPost", "InsertLeave" },
        config = function()
            local lint = require("lint")
            lint.linters_by_ft = {
                go = { "golangcilint" },
            }

            local golangci_config = vim.fn.expand("~/.config/nvim/golangci.yml")

            -- Force golangci-lint to always use this config, ignoring whatever
            -- (or nothing) a given project ships, so the checks are a property
            -- of the editor rather than of each repo.
            local golangcilint = lint.linters.golangcilint
            if golangcilint.args then
                table.insert(golangcilint.args, #golangcilint.args, "--config=" .. golangci_config)
            end

            vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
                callback = function()
                    require("lint").try_lint()
                end,
            })

            -- Apply golangci-lint's own auto-fixes (fieldalignment reordering,
            -- gofumpt/goimports, and anything else that ships a SuggestedFix)
            -- to the current file, then reload the buffer from disk.
            vim.keymap.set("n", "<leader>lf", function()
                if vim.bo.filetype ~= "go" then
                    return
                end
                vim.cmd("silent write")
                local file = vim.api.nvim_buf_get_name(0)
                local bufnr = vim.api.nvim_get_current_buf()
                vim.system(
                    { "golangci-lint", "run", "--fix", "--config=" .. golangci_config, file },
                    { text = true },
                    function()
                        vim.schedule(function()
                            if vim.api.nvim_buf_is_valid(bufnr) then
                                vim.api.nvim_buf_call(bufnr, function()
                                    vim.cmd("edit!")
                                end)
                            end
                            require("lint").try_lint()
                            vim.notify("golangci-lint --fix applied", vim.log.levels.INFO)
                        end)
                    end
                )
            end, { desc = "golangci-lint --fix (struct alignment, formatting, etc.)" })
        end,
    },
}
