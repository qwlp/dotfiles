local function apply_theme_overrides()
    vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
    vim.api.nvim_set_hl(0, "StatusLine", { bg = "NONE" })
end

return {
    {
        "qwlp/gruber-darker.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            vim.cmd.colorscheme("gruber-darker")
            apply_theme_overrides()
        end,
    },
    { "folke/tokyonight.nvim", lazy = true },
    {
        "laytan/cloak.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            enabled = true,
            cloak_character = "*",
            highlight_group = "Comment",
            patterns = {
                {
                    file_pattern = {
                        ".env*",
                        "wrangler.toml",
                        ".dev.vars",
                    },
                    cloak_pattern = "=.+",
                },
            },
        },
    },
    {
        "nvim-mini/mini.icons",
        version = false,
        opts = {},
    },
}
