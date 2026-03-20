return {
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {},
    },
    {
        "nvim-mini/mini.ai",
        version = false,
        opts = {},
    },
    {
        "nvim-mini/mini.surround",
        version = false,
        opts = {},
    },
    {
        "catgoose/nvim-colorizer.lua",
        event = "BufReadPre",
        opts = {
            user_default_options = {
                names = true,
                RGB = true,
                RRGGBB = true,
                css = false,
                mode = "background",
                tailwind = false,
                suppress_deprecation = true,
            },
        },
    },
    {
        "mbbill/undotree",
        cmd = "UndotreeToggle",
        keys = {
            { "<leader>u", "<cmd>UndotreeToggle<cr>", desc = "Toggle undo tree" },
        },
    },
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown" },
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-mini/mini.icons",
        },
        opts = {
            file_types = { "markdown" },
            render_modes = { "n", "c", "t" },
            anti_conceal = { enabled = false },
        },
    },
}
