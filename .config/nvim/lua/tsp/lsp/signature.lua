local M = {}

M.capabilities = {
    dynamicRegistration = false,
    signatureInformation = {
        documentationFormat = { "markdown", "plaintext" },
        parameterInformation = {
            labelOffsetSupport = true,
        },
    },
}

M.opts = {
    bind = true,
    doc_lines = 10,
    floating_window = true,
    -- Keep the popup away from the command line when typing near the bottom.
    floating_window_above_cur_line = true,
    max_height = 8,
    handler_opts = {
        border = "rounded",
    },
    hint_enable = false,
    extra_trigger_chars = { "(", "," },
    always_trigger = false,
    close_timeout = nil,
    auto_close_after = nil,
    toggle_key = "<C-k>",
    toggle_key_flip_floatwin_setting = false,
    timer_interval = 80,
}

function M.attach(bufnr)
    if vim.b[bufnr].tsp_signature_help_setup then
        return
    end

    vim.b[bufnr].tsp_signature_help_setup = true
    require("lsp_signature").on_attach(M.opts, bufnr)
end

return M
