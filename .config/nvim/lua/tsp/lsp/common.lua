local signature = require("tsp.lsp.signature")

local M = {}

function M.on_attach(_, bufnr)
    local map = function(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end

    map("n", "gd", vim.lsp.buf.definition, "LSP definition")
    map("n", "K", vim.lsp.buf.hover, "LSP hover")
    map("n", "<leader>vws", vim.lsp.buf.workspace_symbol, "LSP workspace symbols")
    map("n", "<leader>vd", vim.diagnostic.open_float, "Line diagnostics")
    map("n", "<leader>vca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>vrr", vim.lsp.buf.references, "References")
    map("n", "<leader>vrn", vim.lsp.buf.rename, "Rename symbol")
    map("n", "[d", vim.diagnostic.goto_next, "Next diagnostic")
    map("n", "]d", vim.diagnostic.goto_prev, "Previous diagnostic")

    signature.attach(bufnr)
end

function M.build_capabilities()
    local cmp_lsp = require("cmp_nvim_lsp")
    local capabilities = vim.tbl_deep_extend(
        "force",
        {},
        vim.lsp.protocol.make_client_capabilities(),
        cmp_lsp.default_capabilities()
    )
    capabilities.textDocument.completion.completionItem.snippetSupport = true
    capabilities.textDocument.signatureHelp = signature.capabilities
    return capabilities
end

return M
