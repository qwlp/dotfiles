local M = {}

function M.setup()
    local ai = require("99")
    local cwd = vim.uv.cwd()
    local basename = vim.fs.basename(cwd)

    ai.setup({
        logger = {
            level = ai.DEBUG,
            path = "/tmp/" .. basename .. ".99.debug",
            print_on_error = true,
        },
        model = "fireworks-ai/accounts/fireworks/models/kimi-k2p5",
        completion = {
            custom_rules = {
                "scratch/custom_rules/",
            },
            files = {},
            source = "cmp",
        },
        md_files = {
            "AGENT.md",
        },
    })

    vim.keymap.set("n", "<leader>.", function()
        ai.vibe()
    end, { desc = "99 vibe prompt" })

    vim.keymap.set("v", "<leader>9", function()
        ai.visual()
    end, { desc = "99 visual prompt" })

    vim.keymap.set("v", "<leader>9s", function()
        ai.stop_all_requests()
    end, { desc = "99 stop requests" })

    require("img-clip").setup({})
    vim.keymap.set("n", "<leader>ip", "<cmd>PasteImage<cr>", { desc = "Paste image from clipboard" })
end

return M
