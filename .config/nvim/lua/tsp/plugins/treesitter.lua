local M = {}

function M.setup()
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

    -- Neovim nightly updated markdown injections away from the older
    -- `#set-lang-from-info-string!` directive shipped by our pinned
    -- nvim-treesitter version. Override the query so markdown buffers
    -- do not crash when injected languages are parsed.
    vim.treesitter.query.set("markdown", "injections", [[
(fenced_code_block
  (info_string
    (language) @injection.language)
  (code_fence_content) @injection.content)

((html_block) @injection.content
  (#set! injection.language "html")
  (#set! injection.combined)
  (#set! injection.include-children))

((minus_metadata) @injection.content
  (#set! injection.language "yaml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

((plus_metadata) @injection.content
  (#set! injection.language "toml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

([
  (inline)
  (pipe_table_cell)
] @injection.content
  (#set! injection.language "markdown_inline"))
    ]])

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

    require("treesitter-context").setup({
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
    })
end

return M
