vim.diagnostic.config({
    virtual_text = {
        enabled = true,
        prefix = "●",
    },
    signs = true,
    float = {
        focusable = false,
        style = "minimal",
        border = "rounded",
        source = "always",
        header = "",
        prefix = "",
    },
})
