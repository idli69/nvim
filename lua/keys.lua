--- Set a keymap with a description for mini.clue.
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc })
end

map("n", "<Esc>", "<cmd>nohlsearch<CR>", "Clear search")

map("n", "<leader><leader>", function()
  Snacks.picker.smart()
end, "Smart find")
map("n", "<leader>ff", function()
  Snacks.picker.files()
end, "Files")
map("n", "<leader>fg", function()
  Snacks.picker.grep()
end, "Grep")
map({ "n", "x" }, "<leader>fw", function()
  Snacks.picker.grep_word()
end, "Word under cursor")
map("n", "<leader>fh", function()
  Snacks.picker.help()
end, "Help")
map("n", "<leader>fs", function()
  Snacks.picker.lsp_symbols()
end, "Symbols")
map("n", "<leader>fd", function()
  Snacks.picker.diagnostics()
end, "Diagnostics")
map("n", "<leader>f.", function()
  Snacks.picker.lines()
end, "Lines in file")

map({ "n", "x", "o" }, "s", function()
  require("editor").flash()
end, "Flash")
map({ "n", "x", "o" }, "S", function()
  require("editor").flash_treesitter()
end, "Flash treesitter")
map("n", "-", function()
  require("editor").open_folder()
end, "Open parent folder")

map("n", "<leader>t", function()
  Snacks.terminal.toggle(nil, {
    win = { position = "float", border = "rounded", width = 0.8, height = 0.8 },
  })
end, "Toggle terminal")

map("n", "J", vim.diagnostic.open_float, "Line diagnostic")
map("n", "<leader>U", function()
  vim.pack.update()
end, "Update plugins")

for _, dir in ipairs({ "h", "j", "k", "l" }) do
  map("n", "<C-" .. dir .. ">", "<C-w>" .. dir, "Window " .. dir)
end
map("t", "<Esc><Esc>", [[<C-\><C-n>]], "Leave terminal mode")

map("n", "<C-d>", "<C-d>zz", "Half page down")
map("n", "<C-u>", "<C-u>zz", "Half page up")
map("n", "j", "gj", "Down (wrapped)")
map("n", "k", "gk", "Up (wrapped)")
map("x", "<", "<gv", "Dedent")
map("x", ">", ">gv", "Indent")
