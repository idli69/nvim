if vim.version.lt(vim.version(), "0.12") then
  vim.notify("this config needs neovim 0.12+", vim.log.levels.ERROR)
  return
end

vim.loader.enable()

require("options")
require("autocmds")

--- Turn "user/repo" into a GitHub URL.
local function github(repo)
  return "https://github.com/" .. repo
end

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if not (vim.env.PATH or ""):find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ":" .. (vim.env.PATH or "")
end

vim.pack.add({
  github("vague-theme/vague.nvim"),
  github("folke/snacks.nvim"),
  github("stevearc/oil.nvim"),
  github("nvim-mini/mini.nvim"),
  github("nvim-lualine/lualine.nvim"),
  github("folke/flash.nvim"),
  github("neovim/nvim-lspconfig"),
  github("mason-org/mason.nvim"),
  github("mason-org/mason-lspconfig.nvim"),
  github("WhoIsSethDaniel/mason-tool-installer.nvim"),
  github("nvim-treesitter/nvim-treesitter"),
  github("stevearc/conform.nvim"),
  github("rafamadriz/friendly-snippets"),
  { src = github("saghen/blink.cmp"), version = vim.version.range("1.*") },
})

vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("pack-changed", { clear = true }),
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

require("keys")
require("ui")
require("editor")
require("languages")
require("runner")
