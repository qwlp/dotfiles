local util = require("tsp.core.util")
local tsp_group = util.augroup("Core")
local yank_group = util.augroup("HighlightYank")

vim.filetype.add({
    extension = {
        templ = "templ",
    },
})

vim.api.nvim_create_autocmd("TextYankPost", {
    group = yank_group,
    callback = function()
        vim.hl.on_yank({
            higroup = "IncSearch",
            timeout = 40,
        })
    end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
    group = tsp_group,
    pattern = "*",
    command = [[%s/\s\+$//e]],
})

vim.api.nvim_create_autocmd("FileType", {
    group = tsp_group,
    pattern = { "javascript", "typescript", "javascriptreact", "typescriptreact", "typst", "tex" },
    callback = function()
        vim.opt_local.tabstop = 2
        vim.opt_local.shiftwidth = 2
        vim.opt_local.expandtab = true
        vim.opt_local.autoindent = true
    end,
})
