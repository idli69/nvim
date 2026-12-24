require("vague").setup({ transparent = true })
vim.cmd.colorscheme("vague")

require("snacks").setup({
  notifier = { enabled = true, timeout = 5000 },
  picker = { enabled = true },
  terminal = {
    enabled = true,
    win = { style = "terminal", position = "bottom", height = 0.35 },
  },
})

require("lualine").setup({
  options = {
    theme = "auto",
    icons_enabled = true,
    section_separators = "",
    component_separators = "|",
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = { "filename" },
    lualine_x = { "diagnostics", "filetype" },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})

-- Gets rid of "Press ENTER" pauses.
pcall(function()
  require("vim._core.ui2").enable()
end)

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { current_line = true },
})
