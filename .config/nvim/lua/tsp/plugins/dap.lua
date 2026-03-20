local dap_group = vim.api.nvim_create_augroup("TspDap", { clear = true })

local function focus_matching_buffer(args)
    local target_buf = args.buf

    vim.schedule(function()
        for _, win_id in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_is_valid(win_id) and vim.api.nvim_win_get_buf(win_id) == target_buf then
                vim.api.nvim_set_current_win(win_id)
                return
            end
        end
    end)
end

return {
    {
        "mfussenegger/nvim-dap",
        keys = {
            { "<F8>", function() require("dap").continue() end, desc = "Debug continue" },
            { "<F10>", function() require("dap").step_over() end, desc = "Debug step over" },
            { "<F11>", function() require("dap").step_into() end, desc = "Debug step into" },
            { "<F12>", function() require("dap").step_out() end, desc = "Debug step out" },
            { "<leader>b", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
            {
                "<leader>B",
                function()
                    require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
                end,
                desc = "Set conditional breakpoint",
            },
        },
        config = function()
            require("dap").set_log_level("DEBUG")
        end,
    },
    {
        "rcarriga/nvim-dap-ui",
        dependencies = {
            "mfussenegger/nvim-dap",
            "nvim-neotest/nvim-nio",
        },
        config = function()
            local dap = require("dap")
            local dapui = require("dapui")

            local function layout(name)
                return {
                    elements = {
                        { id = name },
                    },
                    enter = true,
                    size = 40,
                    position = "right",
                }
            end

            local name_to_layout = {
                repl = { layout = layout("repl"), index = 0 },
                stacks = { layout = layout("stacks"), index = 0 },
                scopes = { layout = layout("scopes"), index = 0 },
                console = { layout = layout("console"), index = 0 },
                watches = { layout = layout("watches"), index = 0 },
                breakpoints = { layout = layout("breakpoints"), index = 0 },
            }

            local layouts = {}
            for name, config in pairs(name_to_layout) do
                table.insert(layouts, config.layout)
                name_to_layout[name].index = #layouts
            end

            local function toggle_debug_ui(name)
                dapui.close()
                local layout_config = name_to_layout[name]
                if not layout_config then
                    error("Unknown DAP layout: " .. name)
                end

                local ui = vim.api.nvim_list_uis()[1]
                if ui then
                    layout_config.layout.size = ui.width
                end

                pcall(dapui.toggle, layout_config.index)
            end

            vim.keymap.set("n", "<leader>dr", function() toggle_debug_ui("repl") end, { desc = "Toggle DAP REPL" })
            vim.keymap.set("n", "<leader>ds", function() toggle_debug_ui("stacks") end, { desc = "Toggle DAP stacks" })
            vim.keymap.set("n", "<leader>dw", function() toggle_debug_ui("watches") end, { desc = "Toggle DAP watches" })
            vim.keymap.set("n", "<leader>db", function() toggle_debug_ui("breakpoints") end, { desc = "Toggle DAP breakpoints" })
            vim.keymap.set("n", "<leader>dS", function() toggle_debug_ui("scopes") end, { desc = "Toggle DAP scopes" })
            vim.keymap.set("n", "<leader>dc", function() toggle_debug_ui("console") end, { desc = "Toggle DAP console" })

            vim.api.nvim_create_autocmd("BufEnter", {
                group = dap_group,
                pattern = "*dap-repl*",
                callback = function()
                    vim.wo.wrap = true
                end,
            })

            vim.api.nvim_create_autocmd("BufWinEnter", {
                group = dap_group,
                pattern = { "*dap-repl*", "*DAP Watches*" },
                callback = focus_matching_buffer,
            })

            dapui.setup({
                layouts = layouts,
                enter = true,
            })

            dap.listeners.before.event_terminated.tsp_dapui = function()
                dapui.close()
            end

            dap.listeners.before.event_exited.tsp_dapui = function()
                dapui.close()
            end
        end,
    },
    {
        "jay-babu/mason-nvim-dap.nvim",
        dependencies = {
            "williamboman/mason.nvim",
            "mfussenegger/nvim-dap",
            "leoluz/nvim-dap-go",
        },
        config = function()
            require("mason-nvim-dap").setup({
                ensure_installed = {
                    "delve",
                },
                automatic_installation = true,
                handlers = {
                    function(config)
                        require("mason-nvim-dap").default_setup(config)
                    end,
                    delve = function(config)
                        table.insert(config.configurations, 1, {
                            args = function()
                                return vim.split(vim.fn.input("args> "), " ")
                            end,
                            type = "delve",
                            name = "file",
                            request = "launch",
                            program = "${file}",
                            outputMode = "remote",
                        })

                        table.insert(config.configurations, 1, {
                            args = function()
                                return vim.split(vim.fn.input("args> "), " ")
                            end,
                            type = "delve",
                            name = "file args",
                            request = "launch",
                            program = "${file}",
                            outputMode = "remote",
                        })

                        require("mason-nvim-dap").default_setup(config)
                    end,
                },
            })

            require("dap-go").setup()
        end,
    },
}
