local M = {}

function M.setup()
    local metals = require("metals")
    local lsp_common = require("tsp.lsp.common")
    local metals_codelens = require("tsp.lsp.metals_codelens")
    local group = vim.api.nvim_create_augroup("TspMetals", { clear = true })
    local metals_config = metals.bare_config()

    metals_config.settings = {
        autoImportBuild = "all",
        verboseCompilation = false,
        serverProperties = { "-Xms256m", "-Xmx4g" },
    }
    metals_config.capabilities = lsp_common.build_capabilities()
    metals_config.init_options.statusBarProvider = "on"
    metals_config.on_attach = function(client, attached_bufnr)
        lsp_common.on_attach(client, attached_bufnr)
        local dap_ok, dap_err = pcall(metals.setup_dap)
        if not dap_ok then
            vim.notify("Metals DAP setup failed: " .. tostring(dap_err), vim.log.levels.WARN)
        end

        vim.lsp.codelens.enable(true, { bufnr = attached_bufnr })
        metals_codelens.attach(client, attached_bufnr)

        vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
            buffer = attached_bufnr,
            callback = function()
                if vim.api.nvim_buf_is_valid(attached_bufnr) then
                    vim.lsp.codelens.enable(true, { bufnr = attached_bufnr })
                end
            end,
        })

        vim.keymap.set("n", "<leader>cl", vim.lsp.codelens.run, {
            buffer = attached_bufnr,
            desc = "Run CodeLens",
        })
        vim.keymap.set("n", "<leader>mc", metals.commands, {
            buffer = attached_bufnr,
            desc = "Metals commands",
        })
    end

    local function attach_if_scala(bufnr)
        local filetype = vim.bo[bufnr].filetype
        if filetype ~= "scala" and filetype ~= "sbt" and filetype ~= "java" then
            return
        end

        vim.api.nvim_buf_call(bufnr, function()
            metals.initialize_or_attach(metals_config)
        end)
    end

    vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = { "scala", "sbt", "java" },
        callback = function(args)
            attach_if_scala(args.buf)
        end,
    })

    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(bufnr) then
            attach_if_scala(bufnr)
        end
    end

    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = group,
        callback = function()
            for _, client in ipairs(vim.lsp.get_clients()) do
                if client.name == "metals" then
                    client.stop()
                end
            end
        end,
    })

    require("typst-preview").setup({
        invert_colors = "auto",
    })
end

return M
