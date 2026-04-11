local M = {}

function M.setup()
    vim.g.compile_mode = {
        baleia_setup = true,
        bang_expansion = true,
        default_command = function()
            local filetype = vim.bo.filetype
            if filetype == "python" then
                return "python %"
            elseif filetype == "tex" then
                return "tectonic %"
            elseif filetype == "typst" then
                return "TypstPreview"
            elseif filetype == "scala" then
                return "scala %"
            elseif filetype == "cpp" then
                return "g++ % -o %:r && ./%:r"
            elseif filetype == "gleam" then
                return "gleam run -m %:t:r"
            end
            return "make -k "
        end,
        focus_compilation_buffer = true,
    }

    require("neotest").setup({
        adapters = {
            require("neotest-golang")({
                dap = { justMyCode = false },
            }),
        },
    })

    vim.keymap.set("n", "<leader>tr", function()
        require("neotest").run.run({
            suite = false,
            testify = true,
        })
    end, { desc = "Run nearest test" })

    vim.keymap.set("n", "<leader>tv", function()
        require("neotest").summary.toggle()
    end, { desc = "Toggle test summary" })

    vim.keymap.set("n", "<leader>ts", function()
        require("neotest").run.run({
            suite = true,
            testify = true,
        })
    end, { desc = "Run test suite" })

    vim.keymap.set("n", "<leader>td", function()
        require("neotest").run.run({
            suite = false,
            testify = true,
            strategy = "dap",
        })
    end, { desc = "Debug nearest test" })

    vim.keymap.set("n", "<leader>to", function()
        require("neotest").output.open()
    end, { desc = "Open test output" })

    vim.keymap.set("n", "<leader>ta", function()
        require("neotest").run.run(vim.fn.getcwd())
    end, { desc = "Run all tests in cwd" })
end

return M
