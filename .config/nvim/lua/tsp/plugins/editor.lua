local M = {}

function M.setup()
    require("nvim-autopairs").setup({})
    require("mini.ai").setup({})
    require("mini.surround").setup({})

    require("colorizer").setup({
        user_default_options = {
            names = true,
            RGB = true,
            RRGGBB = true,
            css = false,
            mode = "background",
            tailwind = false,
            suppress_deprecation = true,
        },
    })

    vim.keymap.set("n", "<leader>u", "<cmd>UndotreeToggle<cr>", { desc = "Toggle undo tree" })

    require("render-markdown").setup({
        file_types = { "markdown" },
        render_modes = { "n", "c", "t" },
        anti_conceal = { enabled = false },
    })
end

return M
