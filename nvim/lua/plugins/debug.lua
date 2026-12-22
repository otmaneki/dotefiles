-- Debugger (<leader>d...). Start with <leader>dc; the UI opens and closes with
-- the session. Language packs add their debug adapters (lang/go.lua, lang/rust.lua).

local function dap()
    return require("dap")
end

return {
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            "rcarriga/nvim-dap-ui",
            { "theHamsta/nvim-dap-virtual-text", opts = {} }, -- variable values next to the code
        },
        -- stylua: ignore
        keys = {
            { "<leader>dc", function() dap().continue() end, desc = "Start / continue" },
            { "<leader>db", function() dap().toggle_breakpoint() end, desc = "Toggle breakpoint" },
            { "<leader>dB", function() dap().set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "Conditional breakpoint" },
            { "<leader>dR", function() dap().clear_breakpoints() end, desc = "Remove all breakpoints" },
            { "<leader>do", function() dap().step_over() end, desc = "Step over" },
            { "<leader>di", function() dap().step_into() end, desc = "Step into" },
            { "<leader>dO", function() dap().step_out() end, desc = "Step out" },
            { "<leader>dC", function() dap().run_to_cursor() end, desc = "Run to cursor" },
            { "<leader>dg", function() dap().goto_() end, desc = "Jump to line (skip code)" },
            { "<leader>dj", function() dap().down() end, desc = "Down the stack" },
            { "<leader>dk", function() dap().up() end, desc = "Up the stack" },
            { "<leader>dl", function() dap().run_last() end, desc = "Run last configuration" },
            { "<leader>dp", function() dap().pause() end, desc = "Pause" },
            { "<leader>dr", function() dap().repl.toggle() end, desc = "Toggle REPL" },
            { "<leader>ds", function() dap().session() end, desc = "Current session" },
            { "<leader>dt", function() dap().terminate() end, desc = "Terminate" },
            { "<leader>dw", function() require("dap.ui.widgets").hover() end, desc = "Inspect value under cursor" },
        },
    },

    {
        "rcarriga/nvim-dap-ui",
        lazy = true,
        dependencies = { "nvim-neotest/nvim-nio" },
        opts = {},
        config = function(_, opts)
            local dapui = require("dapui")
            dapui.setup(opts)

            local listeners = dap().listeners
            listeners.after.event_initialized["dapui_config"] = function()
                dapui.open({})
            end
            listeners.before.event_terminated["dapui_config"] = function()
                dapui.close({})
            end
            listeners.before.event_exited["dapui_config"] = function()
                dapui.close({})
            end
        end,
        -- stylua: ignore
        keys = {
            { "<leader>du", function() require("dapui").toggle({}) end, desc = "Toggle debugger UI" },
            { "<leader>de", function() require("dapui").eval() end, mode = { "n", "x" }, desc = "Evaluate expression" },
        },
    },
}
