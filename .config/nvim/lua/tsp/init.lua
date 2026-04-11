-- require("tsp.core.compat")
require("tsp.core.options")
require("tsp.core.keymaps")
require("tsp.core.autocmds")
require("tsp.core.diagnostics")
require("tsp.core.plugins").setup()

pcall(require, "tsp.local")
