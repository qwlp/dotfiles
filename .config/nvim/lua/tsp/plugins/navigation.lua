local M = {}

function M.setup()
    local fff = require("fff")

    local function current_cwd()
        return vim.uv.cwd()
    end

    local function live_grep_query(query, title)
        fff.live_grep({
            cwd = current_cwd(),
            query = query,
            title = title,
        })
    end

    require("oil").setup({
        columns = { "icon" },
        view_options = {
            show_hidden = true,
        },
        skip_confirm_for_simple_edits = true,
    })

    vim.keymap.set("n", "<leader>e", "<cmd>Oil<cr>", { desc = "Open file explorer" })

    vim.g.fff = {
        lazy_sync = true,
        debug = {
            enabled = true,
            show_scores = true,
        },
    }

    vim.api.nvim_create_autocmd("PackChanged", {
        group = vim.api.nvim_create_augroup("TspFff", { clear = true }),
        callback = function(ev)
            local name = ev.data.spec.name
            local kind = ev.data.kind

            if name ~= "fff.nvim" or (kind ~= "install" and kind ~= "update") then
                return
            end

            if not ev.data.active then
                vim.cmd("packadd fff.nvim")
            end

            require("fff.download").download_or_build_binary()
        end,
    })

    vim.schedule(function()
        local download = require("fff.download")
        download.ensure_downloaded({}, function(success, err)
            if success then
                return
            end

            vim.schedule(function()
                vim.notify("fff.nvim binary is unavailable: " .. tostring(err), vim.log.levels.WARN)
            end)
        end)
    end)

    vim.keymap.set("n", "<leader>pf", function()
        fff.find_files({
            cwd = current_cwd(),
            title = "Files",
        })
    end, { desc = "Find files" })

    vim.keymap.set("n", "<leader>g", function()
        fff.find_files({
            cwd = current_cwd(),
            title = "Files (hidden)",
        })
    end, { desc = "Find files not ignored by Git" })

    vim.keymap.set("n", "<leader>pws", function()
        live_grep_query(vim.fn.expand("<cword>"), "Grep word under cursor")
    end, { desc = "Grep word under cursor" })

    vim.keymap.set("n", "<leader>pWs", function()
        live_grep_query(vim.fn.expand("<cWORD>"), "Grep WORD under cursor")
    end, { desc = "Grep WORD under cursor" })

    vim.keymap.set("n", "<leader>ps", function()
        local query = vim.fn.input("Grep > ")
        if query == "" then
            return
        end

        live_grep_query(query, "Prompted grep")
    end, { desc = "Prompted grep" })

    vim.keymap.set("n", "<leader>vh", function()
        local subject = vim.fn.input("Help > ")
        if subject == "" then
            return
        end

        vim.cmd.help(subject)
    end, { desc = "Help tags" })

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

    require("mini.jump2d").setup({
        mappings = {
            start_jumping = "S-<CR>",
        },
    })

    require("trouble").setup({
        icons = false,
    })

    vim.keymap.set("n", "<leader>tt", function()
        require("trouble").toggle()
    end, { desc = "Toggle trouble" })

    vim.keymap.set("n", "[t", function()
        require("trouble").next({ skip_groups = true, jump = true })
    end, { desc = "Next trouble item" })

    vim.keymap.set("n", "]t", function()
        require("trouble").previous({ skip_groups = true, jump = true })
    end, { desc = "Previous trouble item" })
end

return M
