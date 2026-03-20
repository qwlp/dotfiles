local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = {
        { import = "tsp.plugins" },
    },
    change_detection = { notify = false },
    install = {
        colorscheme = { "gruber-darker", "tokyonight" },
    },
    ui = {
        border = "rounded",
    },
})
