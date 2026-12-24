local M = {}

local lazy_group = vim.api.nvim_create_augroup("editor-lazy", { clear = true })

local icons = require("mini.icons")
icons.setup()
icons.mock_nvim_web_devicons()

require("mini.ai").setup()
require("mini.surround").setup()
require("mini.move").setup()

vim.api.nvim_create_autocmd("InsertEnter", {
  group = lazy_group,
  once = true,
  callback = function()
    require("mini.pairs").setup()
  end,
})

local clue = require("mini.clue")
clue.setup({
  triggers = {
    { mode = { "n", "x" }, keys = "<Leader>" },
    { mode = { "n", "x" }, keys = "g" },
    { mode = { "n", "x" }, keys = "z" },
    { mode = "n", keys = "<C-w>" },
    { mode = "n", keys = "[" },
    { mode = "n", keys = "]" },
  },
  clues = {
    clue.gen_clues.g(),
    clue.gen_clues.z(),
    clue.gen_clues.windows(),
    clue.gen_clues.square_brackets(),
    { mode = "n", keys = "<Leader>f", desc = "+find" },
    { mode = "n", keys = "<Leader>c", desc = "+contest" },
  },
  window = { delay = 300 },
})

local function load_flash()
  if package.loaded["flash"] then
    return
  end
  require("flash").setup({
    modes = { search = { enabled = true } },
  })
end

--- Jump to any spot on screen with flash.
function M.flash()
  load_flash()
  require("flash").jump()
end

--- Select a treesitter node with flash.
function M.flash_treesitter()
  load_flash()
  require("flash").treesitter()
end

local function load_oil()
  if package.loaded["oil"] then
    return
  end
  require("oil").setup({
    default_file_explorer = true,
    view_options = { show_hidden = true },
    keymaps = {
      ["q"] = "actions.close",
      ["<C-h>"] = false,
      ["<C-l>"] = false,
    },
  })
end

--- Open oil at `path`, or the current file's folder.
function M.open_folder(path)
  load_oil()
  vim.cmd(path and ("Oil " .. vim.fn.fnameescape(path)) or "Oil")
end

vim.api.nvim_create_autocmd("BufEnter", {
  group = lazy_group,
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" then
      return
    end
    local name = vim.api.nvim_buf_get_name(ev.buf)
    if name ~= "" and vim.fn.isdirectory(name) == 1 then
      M.open_folder(name)
    end
  end,
})

local blink_ready = false

--- Configure blink.cmp once and return its LSP capabilities.
function M.setup_completion()
  if not blink_ready then
    blink_ready = true
    require("blink.cmp").setup({
      keymap = {
        preset = "enter",
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        menu = { scrollbar = false },
        list = { selection = { preselect = false } },
        documentation = { auto_show = true, window = { scrollbar = false } },
      },
      signature = { enabled = true },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    })
  end
  return require("blink.cmp").get_lsp_capabilities()
end

vim.api.nvim_create_autocmd("InsertEnter", {
  group = lazy_group,
  once = true,
  callback = function()
    M.setup_completion()
  end,
})

return M
