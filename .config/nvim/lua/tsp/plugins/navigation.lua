local function mini_pick()
    return require("mini.pick")
end

local function with_preview(open_picker)
    local group = vim.api.nvim_create_augroup("tsp-mini-pick-preview", { clear = false })
    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "MiniPickStart",
        once = true,
        callback = function()
            local pick = mini_pick()
            vim.schedule(function()
                if pick.is_picker_active() then
                    vim.api.nvim_feedkeys(vim.keycode(pick.config.mappings.toggle_preview), "t", false)
                end
            end)
        end,
    })

    open_picker()
end

return {
    {
        "stevearc/oil.nvim",
        lazy = false,
        dependencies = {
            { "nvim-mini/mini.icons", opts = {} },
        },
        opts = {
            columns = { "icon" },
            view_options = {
                show_hidden = true,
            },
            skip_confirm_for_simple_edits = true,
        },
        keys = {
            { "<leader>e", "<cmd>Oil<cr>", desc = "Open file explorer" },
        },
    },
    --[[
    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.5",
        cmd = "Telescope",
        dependencies = {
            "nvim-lua/plenary.nvim",
        },
        opts = {
            defaults = {
                file_ignore_patterns = { "^node_modules/" },
                layout_strategy = "horizontal",
                layout_config = {
                    horizontal = {
                        width = 0.98,
                        preview_width = 0.4,
                        preview_cutoff = 0,
                    },
                },
            },
        },
        keys = function()
            local builtin = require("telescope.builtin")
            return {
                { "<leader>pf", builtin.find_files, desc = "Find files" },
                {
                    "<leader>g",
                    function()
                        builtin.find_files({
                            hidden = true,
                            no_ignore = false,
                            find_command = {
                                "fd",
                                "--type",
                                "f",
                                "--hidden",
                                "--exclude",
                                ".git",
                            },
                        })
                    end,
                    desc = "Find files not ignored by Git",
                },
                {
                    "<leader>pws",
                    function()
                        builtin.grep_string({ search = vim.fn.expand("<cword>") })
                    end,
                    desc = "Grep word under cursor",
                },
                {
                    "<leader>pWs",
                    function()
                        builtin.grep_string({ search = vim.fn.expand("<cWORD>") })
                    end,
                    desc = "Grep WORD under cursor",
                },
                {
                    "<leader>ps",
                    function()
                        builtin.grep_string({ search = vim.fn.input("Grep > ") })
                    end,
                    desc = "Prompted grep",
                },
                { "<leader>vh", builtin.help_tags,  desc = "Help tags" },
            }
        end,
    },
    ]]
    {
        "nvim-mini/mini.pick",
        version = false,
        cmd = "Pick",
        opts = {
            options = {
                use_cache = true,
            },
            source = {
                cwd = vim.loop.cwd(),
            },
            window = {
                config = function()
                    local height = math.floor(0.8 * vim.o.lines)
                    local width = math.floor(0.98 * vim.o.columns)

                    return {
                        anchor = "NW",
                        height = height,
                        width = width,
                        row = math.floor(0.5 * (vim.o.lines - height)),
                        col = math.floor(0.5 * (vim.o.columns - width)),
                    }
                end,
            },
        },
        config = function(_, opts)
            local ui_select_orig = vim.ui.select
            require("mini.pick").setup(opts)
            vim.ui.select = ui_select_orig
        end,
        keys = {
            {
                "<leader>pf",
                function()
                    with_preview(function()
                        mini_pick().builtin.files()
                    end)
                end,
                desc = "Find files",
            },
            {
                "<leader>g",
                function()
                    with_preview(function()
                        mini_pick().builtin.cli({
                            command = {
                                "fd",
                                "--type",
                                "f",
                                "--hidden",
                                "--exclude",
                                ".git",
                            },
                        }, {
                            source = {
                                name = "Files (hidden)",
                                cwd = vim.loop.cwd(),
                            },
                        })
                    end)
                end,
                desc = "Find files not ignored by Git",
            },
            {
                "<leader>pws",
                function()
                    with_preview(function()
                        mini_pick().builtin.grep({ pattern = vim.fn.expand("<cword>") })
                    end)
                end,
                desc = "Grep word under cursor",
            },
            {
                "<leader>pWs",
                function()
                    with_preview(function()
                        mini_pick().builtin.grep({ pattern = vim.fn.expand("<cWORD>") })
                    end)
                end,
                desc = "Grep WORD under cursor",
            },
            {
                "<leader>ps",
                function()
                    with_preview(function()
                        mini_pick().builtin.grep({ pattern = vim.fn.input("Grep > ") })
                    end)
                end,
                desc = "Prompted grep",
            },
            {
                "<leader>vh",
                function()
                    mini_pick().builtin.help()
                end,
                desc = "Help tags",
            },
        },
    },
    {
        "ThePrimeagen/harpoon",
        branch = "harpoon2",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            local harpoon = require("harpoon")

            harpoon:setup()

            vim.keymap.set("n", "<leader>A", function()
                harpoon:list():prepend()
            end, { desc = "Harpoon prepend file" })

            vim.keymap.set("n", "<leader>a", function()
                harpoon:list():add()
            end, { desc = "Harpoon add file" })

            vim.keymap.set("n", "<C-e>", function()
                harpoon.ui:toggle_quick_menu(harpoon:list())
            end, { desc = "Harpoon quick menu" })

            vim.keymap.set("n", "<C-j>", function()
                harpoon:list():select(1)
            end, { desc = "Harpoon file 1" })

            vim.keymap.set("n", "<C-k>", function()
                harpoon:list():select(2)
            end, { desc = "Harpoon file 2" })

            vim.keymap.set("n", "<C-l>", function()
                harpoon:list():select(3)
            end, { desc = "Harpoon file 3" })

            vim.keymap.set("n", "<C-;>", function()
                harpoon:list():select(4)
            end, { desc = "Harpoon file 4" })

            vim.keymap.set("n", "<leader><C-j>", function()
                harpoon:list():replace_at(1)
            end, { desc = "Harpoon replace file 1" })

            vim.keymap.set("n", "<leader><C-k>", function()
                harpoon:list():replace_at(2)
            end, { desc = "Harpoon replace file 2" })

            vim.keymap.set("n", "<leader><C-l>", function()
                harpoon:list():replace_at(3)
            end, { desc = "Harpoon replace file 3" })

            vim.keymap.set("n", "<leader><C-;>", function()
                harpoon:list():replace_at(4)
            end, { desc = "Harpoon replace file 4" })
        end,
    },
    {
        "nvim-mini/mini.jump2d",
        version = false,
        opts = {
            mappings = {
                start_jumping = "S-<CR>",
            },
        },
    },
    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        opts = {
            icons = false,
        },
        keys = {
            {
                "<leader>tt",
                function()
                    require("trouble").toggle()
                end,
                desc = "Toggle trouble",
            },
            {
                "[t",
                function()
                    require("trouble").next({ skip_groups = true, jump = true })
                end,
                desc = "Next trouble item",
            },
            {
                "]t",
                function()
                    require("trouble").previous({ skip_groups = true, jump = true })
                end,
                desc = "Previous trouble item",
            },
        },
    },
}
