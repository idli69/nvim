vim.opt_local.expandtab = false
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4

vim.keymap.set("n", "<leader>r", require("runner").run, { buffer = true, desc = "Run in terminal" })
