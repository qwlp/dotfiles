return {
    {
        "scalameta/nvim-metals",
        ft = { "scala", "sbt", "java" },
        dependencies = {
            "nvim-lua/plenary.nvim",
            "mfussenegger/nvim-dap",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            local metals = require("metals")
            local lsp_common = require("tsp.lsp.common")
            local metals_codelens = require("tsp.lsp.metals_codelens")
            local group = vim.api.nvim_create_augroup("TspMetals", { clear = true })

            local function find_scalafmt_config(bufnr)
                local bufname = vim.api.nvim_buf_get_name(bufnr)
                if bufname == "" then
                    return nil
                end

                local startpath = vim.fs.dirname(bufname)
                if not startpath then
                    return nil
                end

                return vim.fs.find(".scalafmt.conf", {
                    path = startpath,
                    upward = true,
                    stop = vim.loop.os_homedir(),
                })[1]
            end

            local function build_metals_config(bufnr)
                local metals_config = metals.bare_config()

                metals_config.settings = {
                    autoImportBuild = "all",
                    verboseCompilation = false,
                    metals = {
                        useGlobalExecutable = true,
                    },
                }

                local scalafmt_config = find_scalafmt_config(bufnr)
                if scalafmt_config then
                    metals_config.settings.scalafmtConfigPath = scalafmt_config
                end

                metals_config.capabilities = lsp_common.build_capabilities()
                metals_config.init_options = {
                    statusBarProvider = "off",
                }
                metals_config.handlers = {
                    ["window/logMessage"] = function() end,
                }
                metals_config.on_attach = function(client, attached_bufnr)
                    lsp_common.on_attach(client, attached_bufnr)

                    local function refresh_codelens()
                        if not vim.api.nvim_buf_is_valid(attached_bufnr) then
                            return
                        end

                        if vim.bo[attached_bufnr].buftype ~= "" then
                            return
                        end

                        local name = vim.api.nvim_buf_get_name(attached_bufnr)
                        if name == "" or not vim.uv.fs_stat(name) then
                            return
                        end

                        vim.lsp.codelens.enable(true, { bufnr = attached_bufnr })
                    end

                    local dap_ok, dap_err = pcall(metals.setup_dap)
                    if not dap_ok then
                        vim.notify(
                            "Metals DAP setup failed: " .. tostring(dap_err),
                            vim.log.levels.WARN
                        )
                    end

                    refresh_codelens()
                    metals_codelens.attach(client, attached_bufnr)

                    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
                        buffer = attached_bufnr,
                        callback = refresh_codelens,
                    })

                    vim.keymap.set("n", "<leader>cl", function()
                        vim.lsp.codelens.run()
                        refresh_codelens()
                    end, { buffer = attached_bufnr, desc = "Refresh and Run CodeLens" })
                    vim.keymap.set("n", "<leader>mc", metals.commands, { buffer = attached_bufnr, desc = "Metals commands" })
                end

                return metals_config
            end

            local function import_build_when_ready(bufnr, attempts_left)
                local clients = vim.lsp.get_clients({ buffer = bufnr, name = "metals" })
                if #clients > 0 then
                    metals.import_build()
                    return
                end

                if attempts_left <= 0 then
                    return
                end

                vim.defer_fn(function()
                    import_build_when_ready(bufnr, attempts_left - 1)
                end, 300)
            end

            vim.api.nvim_create_autocmd("FileType", {
                group = group,
                pattern = { "scala", "sbt", "java" },
                callback = function(args)
                    metals.initialize_or_attach(build_metals_config(args.buf))
                end,
            })

            vim.api.nvim_create_autocmd("BufWritePost", {
                group = group,
                pattern = {
                    "build.sbt",
                    "*.sbt",
                    "project/*.scala",
                    "project/*.sbt",
                    "build.sc",
                    "build.mill",
                    "settings.gradle",
                    "pom.xml",
                },
                callback = function(args)
                    vim.schedule(function()
                        metals.initialize_or_attach(build_metals_config(args.buf))
                        import_build_when_ready(args.buf, 10)
                    end)
                end,
            })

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
        end,
    },
    {
        "chomosuke/typst-preview.nvim",
        ft = "typst",
        version = "1.*",
        opts = {
            invert_colors = "auto",
        },
    },
}
