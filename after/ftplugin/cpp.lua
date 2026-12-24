vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4
vim.opt_local.expandtab = true

local runner = require("runner")
local function map(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { buffer = true, desc = desc })
end

map("<leader>r", runner.run, "Run in terminal")
map("<leader>i", runner.open_test_files, "Open test files")
map("<leader>cc", function()
  runner.check(false)
end, "Check answer")
map("<leader>s", function()
  runner.check(true)
end, "Check with sanitizers")
map("<leader>b", runner.debug, "Debug with gdb")
map("<leader>cp", runner.insert_template, "Contest template")
