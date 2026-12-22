-- Test runner (<leader>t...). Each language registers its adapter in
-- `opts.adapters`, keyed by the adapter's module name, with its options as the
-- value: see lang/go.lua and lang/rust.lua.

local function neotest()
    return require("neotest")
end

return {
    {
        "nvim-neotest/neotest",
        dependencies = {
            "nvim-neotest/nvim-nio",
            "nvim-lua/plenary.nvim",
            "nvim-treesitter/nvim-treesitter",
        },
        opts = {
            adapters = {},
        },
        config = function(_, opts)
            -- Turn { ["module.name"] = adapter_options } into the list neotest expects.
            local adapters = {}
            for name, adapter_opts in pairs(opts.adapters) do
                if adapter_opts ~= false then
                    local adapter = require(name)
                    if type(adapter_opts) == "table" and not vim.tbl_isempty(adapter_opts) then
                        local meta = getmetatable(adapter)
                        if adapter.setup then
                            adapter.setup(adapter_opts)
                        elseif meta and meta.__call then
                            adapter = adapter(adapter_opts)
                        else
                            error("neotest adapter " .. name .. " does not accept options")
                        end
                    end
                    adapters[#adapters + 1] = adapter
                end
            end
            opts.adapters = adapters

            neotest().setup(opts)
        end,
        -- stylua: ignore
        keys = {
            { "<leader>tn", function() neotest().run.run() end, desc = "Run nearest test" },
            { "<leader>tr", function() neotest().run.run() end, desc = "Run nearest test" },
            { "<leader>tf", function() neotest().run.run(vim.fn.expand("%")) end, desc = "Run tests in this file" },
            { "<leader>tA", function() neotest().run.run(vim.uv.cwd()) end, desc = "Run all tests under cwd" },
            { "<leader>tS", function() neotest().run.run({ suite = true }) end, desc = "Run whole suite" },
            { "<leader>tl", function() neotest().run.run_last() end, desc = "Re-run last test" },
            { "<leader>td", function() neotest().run.run({ suite = false, strategy = "dap" }) end, desc = "Debug nearest test" },
            { "<leader>tx", function() neotest().run.stop() end, desc = "Stop running test" },
            { "<leader>ta", function() neotest().run.attach() end, desc = "Attach to running test" },
            { "<leader>ts", function() neotest().summary.toggle() end, desc = "Toggle test summary" },
            { "<leader>to", function() neotest().output.open({ enter = true, auto_close = true }) end, desc = "Show test output" },
            { "<leader>tO", function() neotest().output_panel.toggle() end, desc = "Toggle output panel" },
        },
    },
}
