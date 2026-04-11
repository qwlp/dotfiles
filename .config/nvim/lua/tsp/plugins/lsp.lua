local signature = require("tsp.lsp.signature")
local lsp_common = require("tsp.lsp.common")

local M = {}

function M.setup()
    local lsp_util = require("lspconfig.util")
    local mason_lspconfig = require("mason-lspconfig")
    local cmp = require("cmp")
    local luasnip = require("luasnip")
    local capabilities = lsp_common.build_capabilities()

    require("lsp_signature").setup(signature.opts)

    require("conform").setup({
        format_on_save = {
            timeout_ms = 500,
            lsp_format = "fallback",
        },
        formatters_by_ft = {
            c = { "clang-format" },
            cpp = { "clang-format" },
            lua = { "stylua" },
            go = { "gofmt" },
            javascript = { "prettier" },
            javascriptreact = { "prettier" },
            typescript = { "prettier" },
            typescriptreact = { "prettier" },
            css = { "prettier" },
            elixir = { "mix" },
            python = { "ruff_format" },
            typst = { "typstyle" },
            tex = { "tex-fmt" },
        },
        formatters = {
            ["clang-format"] = {
                prepend_args = { "-style=file", "-fallback-style=LLVM" },
            },
        },
    })

    vim.keymap.set("n", "<leader>f", function()
        require("conform").format({ bufnr = 0 })
    end, { desc = "Format buffer" })

    require("fidget").setup({
        progress = {
            ignore = { "metals" },
        },
    })

    require("mason").setup()

    luasnip.setup({
        history = true,
        region_check_events = "InsertEnter",
        delete_check_events = "InsertLeave",
    })

    require("luasnip.loaders.from_lua").load({
        paths = { vim.fn.expand("~/.config/nvim/snippets") },
    })

    cmp.setup({
        enabled = function()
            return vim.bo.ft ~= "sql"
        end,
        snippet = {
            expand = function(args)
                luasnip.lsp_expand(args.body)
            end,
        },
        mapping = cmp.mapping.preset.insert({
            ["<C-p>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
            ["<C-n>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
            ["<C-y>"] = cmp.mapping.confirm({ select = true }),
            ["<C-Space>"] = cmp.mapping.complete(),
        }),
        sources = cmp.config.sources({
            { name = "nvim_lsp" },
            { name = "luasnip" },
        }, {
            { name = "buffer" },
        }),
    })

    cmp.setup.cmdline("/", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = {
            { name = "buffer" },
        },
    })

    cmp.setup.cmdline(":", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources({
            { name = "path" },
        }, {
            { name = "cmdline" },
        }),
    })

    local servers = {
        clangd = {},
        gopls = {},
        lua_ls = {
            settings = {
                Lua = {
                    format = {
                        enable = true,
                        defaultConfig = {
                            indent_style = "space",
                            indent_size = "2",
                        },
                    },
                },
            },
        },
        pyright = {
            before_init = function(_, config)
                local root_dir = config.root_dir
                if not root_dir then
                    return
                end

                local venv_python = lsp_util.path.join(root_dir, ".venv", "bin", "python")
                if vim.uv.fs_stat(venv_python) then
                    config.settings = config.settings or {}
                    config.settings.python = config.settings.python or {}
                    config.settings.python.pythonPath = venv_python
                end
            end,
            settings = {
                python = {
                    analysis = {
                        autoSearchPaths = true,
                        useLibraryCodeForTypes = true,
                        diagnosticMode = "workspace",
                    },
                },
            },
        },
        rust_analyzer = {},
        tailwindcss = {
            filetypes = { "html", "css", "scss", "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte", "heex" },
        },
        texlab = {},
        ts_ls = {},
        zls = {
            root_dir = lsp_util.root_pattern(".git", "build.zig", "zls.json"),
            settings = {
                zls = {
                    enable_inlay_hints = true,
                    enable_snippets = true,
                    warn_style = true,
                },
            },
        },
        gleam = {},
        harper_ls = {
            filetypes = { "typst", "tex", "markdown" },
            settings = {
                ["harper-ls"] = {
                    linters = {
                        SpellCheck = true,
                        SentenceCapitalization = false,
                        UnclosedQuotes = true,
                        RepeatedWords = true,
                    },
                },
            },
        },
    }

    mason_lspconfig.setup({
        ensure_installed = {
            "clangd",
            "gopls",
            "lua_ls",
            "pyright",
            "rust_analyzer",
            "tailwindcss",
            "texlab",
            "ts_ls",
            "zls",
            "harper_ls",
        },
        automatic_enable = false,
    })

    for server_name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend("force", capabilities, server.capabilities or {})
        server.on_attach = server.on_attach or lsp_common.on_attach
        vim.lsp.config(server_name, server)
        vim.lsp.enable(server_name)
    end

    vim.g.zig_fmt_parse_errors = 0
    vim.g.zig_fmt_autosave = 0
end

return M
