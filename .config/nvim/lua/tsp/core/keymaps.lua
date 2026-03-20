local map = require("tsp.core.util").map
local has_compiled = false

local function compile_or_recompile()
    if has_compiled then
        vim.cmd.Recompile()
        return
    end

    vim.cmd.Compile()
    has_compiled = true
end

map("v", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selected lines down" })
map("v", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selected lines up" })

map("n", "J", "mzJ`z", { desc = "Join lines and keep cursor centered" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up centered" })
map("n", "n", "nzzzv", { desc = "Next search result centered" })
map("n", "N", "Nzzzv", { desc = "Previous search result centered" })
map("n", "=ap", "ma=ap'a", { desc = "Reindent paragraph" })

map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit window" })
map("n", "<leader>w", "<cmd>w<cr><esc>", { desc = "Write buffer" })
map("n", "<leader><leader>", "<cmd>source $MYVIMRC<cr>", { desc = "Reload config" })

map("n", "<leader>r", compile_or_recompile, { desc = "Compile current buffer" })
map("n", "<leader>im", "odef main(args: Array[String]) =<cr><tab>", { desc = "Insert Scala main method" })
map("n", "<leader>zig", "<cmd>LspRestart<cr>", { desc = "Restart LSP clients" })

map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking replaced text" })
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })
map({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })

map("i", "<C-c>", "<Esc>", { desc = "Escape insert mode" })
map("n", "Q", "<nop>", { desc = "Disable Ex mode" })

map("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<cr>", { desc = "Open tmux sessionizer" })
map("n", "<leader>sh", "<cmd>silent !tmux-sessionizer -s 0 --vsplit<cr>", { desc = "Open tmux sessionizer split" })
map("n", "<M-H>", "<cmd>silent !tmux neww tmux-sessionizer -s 0<cr>", { desc = "Open tmux sessionizer window" })

-- map("n", "<C-k>", "<cmd>cnext<cr>zz", { desc = "Next quickfix item" })
-- map("n", "<C-j>", "<cmd>cprev<cr>zz", { desc = "Previous quickfix item" })
map("n", "<leader>k", "<cmd>lnext<cr>zz", { desc = "Next location list item" })
map("n", "<leader>j", "<cmd>lprev<cr>zz", { desc = "Previous location list item" })

map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Substitute word under cursor" })
map("n", "<leader>x", "<cmd>!chmod +x %<cr>", { silent = true, desc = "Make current file executable" })
map("n", "<M-t>", "<cmd>vnew | terminal<cr>", { desc = "Open vertical terminal" })
map("n", "<M-;>", "<cmd>split<cr>", { desc = "Horizonal split" })

map({ "n", "t" }, "<M-h>", [[<C-\><C-n><C-w>h]], { desc = "Go to left window" })
map({ "n", "t" }, "<M-j>", [[<C-\><C-n><C-w>j]], { desc = "Go to lower window" })
map({ "n", "t" }, "<M-k>", [[<C-\><C-n><C-w>k]], { desc = "Go to upper window" })
map({ "n", "t" }, "<M-l>", [[<C-\><C-n><C-w>l]], { desc = "Go to right window" })
map({ "n", "t" }, "<M-.>", [[<C-\><C-n><C-w>2>]], { desc = "Increase pane size" })
map({ "n", "t" }, "<M-,>", [[<C-\><C-n><C-w>2<]], { desc = "Decrease pane size" })
map({ "n", "t" }, "<M-i>", [[<C-\><C-n><C-w>2+]], { desc = "Increase pane height" })
map({ "n", "t" }, "<M-o>", [[<C-\><C-n><C-w>2-]], { desc = "Decrease pane height" })
