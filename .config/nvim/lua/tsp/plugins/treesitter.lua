return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master",
        build = ":TSUpdate",
        dependencies = {
            "nvim-treesitter/nvim-treesitter-textobjects",
        },
        config = function()
            require("nvim-treesitter.configs").setup({
                ensure_installed = {
                    "vim",
                    "vimdoc",
                    "lua",
                    "bash",
                    "javascript",
                    "typescript",
                    "tsx",
                    "json",
                    "jsonc",
                    "html",
                    "css",
                    "go",
                    "gomod",
                    "gowork",
                    "python",
                    "rust",
                    "c",
                    "cpp",
                    "zig",
                    "scala",
                    "markdown",
                    "markdown_inline",
                    "query",
                },
                sync_install = false,
                auto_install = false,
                indent = {
                    enable = true,
                },
                highlight = {
                    enable = true,
                    disable = { "html" },
                    additional_vim_regex_highlighting = { "markdown" },
                },
            })

            local parser_config = require("nvim-treesitter.parsers").get_parser_configs()

            parser_config.templ = {
                install_info = {
                    url = "https://github.com/vrischmann/tree-sitter-templ.git",
                    files = { "src/parser.c", "src/scanner.c" },
                    branch = "master",
                },
            }

            parser_config.typst = {
                install_info = {
                    url = "https://github.com/uben0/tree-sitter-typst.git",
                    files = { "src/parser.c", "src/scanner.c" },
                    branch = "master",
                },
            }

            vim.treesitter.language.register("templ", "templ")
            vim.treesitter.language.register("typst", "typst")
        end,
    },
    {
        "nvim-treesitter/nvim-treesitter-context",
        event = "VeryLazy",
        opts = {
            enable = true,
            multiwindow = false,
            max_lines = 0,
            min_window_height = 0,
            line_numbers = true,
            multiline_threshold = 20,
            trim_scope = "outer",
            mode = "cursor",
            separator = nil,
            zindex = 20,
        },
    },
}
