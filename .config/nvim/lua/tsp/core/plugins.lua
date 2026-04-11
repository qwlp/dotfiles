local M = {}

local specs = {
    -- UI
    { src = "https://github.com/qwlp/gruber-darker.nvim", name = "gruber-darker.nvim" },
    { src = "https://github.com/laytan/cloak.nvim", name = "cloak.nvim" },
    { src = "https://github.com/nvim-mini/mini.icons", name = "mini.icons" },

    -- Editing
    { src = "https://github.com/windwp/nvim-autopairs", name = "nvim-autopairs" },
    { src = "https://github.com/nvim-mini/mini.ai", name = "mini.ai" },
    { src = "https://github.com/nvim-mini/mini.surround", name = "mini.surround" },
    { src = "https://github.com/catgoose/nvim-colorizer.lua", name = "nvim-colorizer.lua" },
    { src = "https://github.com/mbbill/undotree", name = "undotree" },
    { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim", name = "render-markdown.nvim" },

    -- Navigation
    { src = "https://github.com/stevearc/oil.nvim", name = "oil.nvim" },
    { src = "https://github.com/dmtrKovalenko/fff.nvim", name = "fff.nvim" },
    { src = "https://github.com/ThePrimeagen/harpoon", name = "harpoon" },
    { src = "https://github.com/nvim-mini/mini.jump2d", name = "mini.jump2d" },
    { src = "https://github.com/folke/trouble.nvim", name = "trouble.nvim" },

    -- LSP and completion
    { src = "https://github.com/ray-x/lsp_signature.nvim", name = "lsp_signature.nvim" },
    { src = "https://github.com/stevearc/conform.nvim", name = "conform.nvim" },
    { src = "https://github.com/neovim/nvim-lspconfig", name = "nvim-lspconfig" },
    { src = "https://github.com/williamboman/mason.nvim", name = "mason.nvim" },
    { src = "https://github.com/williamboman/mason-lspconfig.nvim", name = "mason-lspconfig.nvim" },
    { src = "https://github.com/hrsh7th/cmp-nvim-lsp", name = "cmp-nvim-lsp" },
    { src = "https://github.com/hrsh7th/cmp-buffer", name = "cmp-buffer" },
    { src = "https://github.com/hrsh7th/cmp-path", name = "cmp-path" },
    { src = "https://github.com/hrsh7th/cmp-cmdline", name = "cmp-cmdline" },
    { src = "https://github.com/hrsh7th/nvim-cmp", name = "nvim-cmp" },
    { src = "https://github.com/L3MON4D3/LuaSnip", name = "LuaSnip" },
    { src = "https://github.com/saadparwaiz1/cmp_luasnip", name = "cmp_luasnip" },
    { src = "https://github.com/j-hui/fidget.nvim", name = "fidget.nvim" },

    -- Treesitter
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "nvim-treesitter" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", name = "nvim-treesitter-textobjects" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-context", name = "nvim-treesitter-context" },

    -- Git
    { src = "https://github.com/nvim-lua/plenary.nvim", name = "plenary.nvim" },
    { src = "https://github.com/kdheepak/lazygit.nvim", name = "lazygit.nvim" },

    -- Extras
    { src = "https://github.com/ThePrimeagen/99", name = "99" },
    { src = "https://github.com/HakonHarnes/img-clip.nvim", name = "img-clip.nvim" },
    { src = "https://github.com/thePrimeagen/vim-be-good", name = "vim-be-good" },

    -- Testing
    { src = "https://github.com/ej-shafran/compile-mode.nvim", name = "compile-mode.nvim" },
    { src = "https://github.com/m00qek/baleia.nvim", name = "baleia.nvim" },
    { src = "https://github.com/nvim-neotest/neotest", name = "neotest" },
    { src = "https://github.com/nvim-neotest/nvim-nio", name = "nvim-nio" },
    { src = "https://github.com/antoinemadec/FixCursorHold.nvim", name = "FixCursorHold.nvim" },
    { src = "https://github.com/fredrikaverpil/neotest-golang", name = "neotest-golang" },
    { src = "https://github.com/leoluz/nvim-dap-go", name = "nvim-dap-go" },

    -- Debugging
    { src = "https://github.com/mfussenegger/nvim-dap", name = "nvim-dap" },
    { src = "https://github.com/rcarriga/nvim-dap-ui", name = "nvim-dap-ui" },
    { src = "https://github.com/jay-babu/mason-nvim-dap.nvim", name = "mason-nvim-dap.nvim" },

    -- Languages
    { src = "https://github.com/scalameta/nvim-metals", name = "nvim-metals" },
    { src = "https://github.com/chomosuke/typst-preview.nvim", name = "typst-preview.nvim" },
}

local setup_modules = {
    "tsp.plugins.ui",
    "tsp.plugins.editor",
    "tsp.plugins.navigation",
    "tsp.plugins.lsp",
    "tsp.plugins.treesitter",
    "tsp.plugins.git",
    "tsp.plugins.extras",
    "tsp.plugins.testing",
    "tsp.plugins.dap",
    "tsp.plugins.lang",
}

local function plugin_names(arg_lead)
    local matches = {}
    local pattern = "^" .. vim.pesc(arg_lead)

    for _, spec in ipairs(specs) do
        if spec.name:match(pattern) then
            matches[#matches + 1] = spec.name
        end
    end

    return matches
end

local function parse_names(args)
    if args == "" then
        return nil
    end

    return vim.split(args, "%s+", { trimempty = true })
end

local function register_commands()
    vim.api.nvim_create_user_command("PackUpdate", function(opts)
        vim.pack.update(parse_names(opts.args), {
            force = opts.bang,
        })
    end, {
        nargs = "*",
        bang = true,
        complete = plugin_names,
        desc = "Update vim.pack plugins (! skips confirmation)",
    })

    vim.api.nvim_create_user_command("PackSync", function(opts)
        vim.pack.update(parse_names(opts.args), {
            force = opts.bang,
            offline = true,
            target = "lockfile",
        })
    end, {
        nargs = "*",
        bang = true,
        complete = plugin_names,
        desc = "Sync vim.pack plugins to lockfile revisions",
    })
end

local function register_hooks()
    vim.api.nvim_create_autocmd("PackChanged", {
        group = vim.api.nvim_create_augroup("TspPackHooks", { clear = true }),
        callback = function(ev)
            if ev.data.spec.name ~= "nvim-treesitter" then
                return
            end
            if ev.data.kind ~= "install" and ev.data.kind ~= "update" then
                return
            end

            vim.schedule(function()
                pcall(vim.cmd, "packadd nvim-treesitter")
                pcall(vim.cmd, "TSUpdate")
            end)
        end,
    })
end

local function install_plugins()
    vim.pack.add(specs, {
        confirm = false,
        load = false,
    })
end

local function load_plugins()
    for _, spec in ipairs(specs) do
        vim.cmd("packadd " .. spec.name)
    end
end

local function configure_plugins()
    for _, module in ipairs(setup_modules) do
        require(module).setup()
    end
end

function M.setup()
    register_commands()
    register_hooks()
    install_plugins()
    load_plugins()
    configure_plugins()
end

return M
