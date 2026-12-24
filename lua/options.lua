vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.scrolloff = 8
vim.o.wrap = false
vim.o.winborder = "rounded"
vim.o.showmode = false
vim.o.termguicolors = true
vim.o.fillchars = "eob: "

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.smartindent = true

vim.o.undofile = true
vim.o.confirm = true
vim.o.clipboard = "unnamedplus"
vim.o.inccommand = "split"
vim.o.autoread = true
vim.o.updatetime = 250
vim.o.timeoutlen = 400
vim.o.mouse = "a"
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.splitright = true
vim.o.splitbelow = true

for _, provider in ipairs({ "node", "perl", "python3", "ruby" }) do
  vim.g["loaded_" .. provider .. "_provider"] = 0
end
