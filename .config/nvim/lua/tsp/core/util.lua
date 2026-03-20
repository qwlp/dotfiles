local M = {}

function M.augroup(name)
    return vim.api.nvim_create_augroup("Tsp" .. name, { clear = true })
end

function M.map(mode, lhs, rhs, opts)
    opts = opts or {}
    vim.keymap.set(mode, lhs, rhs, opts)
end

function M.safe_require(name)
    local ok, mod = pcall(require, name)
    if ok then
        return mod
    end
    return nil
end

function M.has(module)
    return package.loaded[module] ~= nil or M.safe_require(module) ~= nil
end

function M.is_executable(bin)
    return vim.fn.executable(bin) == 1
end

return M
