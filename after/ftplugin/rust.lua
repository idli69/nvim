vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4
vim.opt_local.expandtab = true

vim.keymap.set("n", "<leader>r", require("runner").run, { buffer = true, desc = "Run in terminal" })
