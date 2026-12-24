-- Don't let mason-tool-installer refresh Mason's registry on startup.
pcall(vim.api.nvim_del_augroup_by_name, "mti_start")

local lang_group = vim.api.nvim_create_augroup("languages", { clear = true })

--- Check if `bin` exists on PATH.
local function has(bin)
  return vim.fn.executable(bin) == 1
end

local lsp_by_ft = {
  c = { { server = "clangd", bin = "clangd", pkg = "clangd" } },
  cpp = { { server = "clangd", bin = "clangd", pkg = "clangd" } },
  go = { { server = "gopls", bin = "gopls", pkg = "gopls", needs = "go" } },
  python = {
    { server = "ty", bin = "ty", pkg = "ty", needs = "python3" },
    { server = "ruff", bin = "ruff", pkg = "ruff" },
  },
  lua = { { server = "emmylua_ls", bin = "emmylua_ls", pkg = "emmylua_ls" } },
  javascript = { { server = "tsc", bin = "tsc", pkg = "tsc", needs = "npm" } },
  javascriptreact = { { server = "tsc", bin = "tsc", pkg = "tsc", needs = "npm" } },
  typescript = { { server = "tsc", bin = "tsc", pkg = "tsc", needs = "npm" } },
  typescriptreact = { { server = "tsc", bin = "tsc", pkg = "tsc", needs = "npm" } },
  nix = { { server = "nil_ls", bin = "nil", pkg = "nil" } },
}

local formatter_pkg_by_ft = {
  c = { bin = "clang-format", pkg = "clang-format" },
  cpp = { bin = "clang-format", pkg = "clang-format" },
  python = { bin = "ruff", pkg = "ruff" },
  lua = { bin = "stylua", pkg = "stylua" },
  nix = { bin = "nixfmt", pkg = "nixfmt" },
  javascript = { bin = "prettier", pkg = "prettier", needs = "npm" },
  typescript = { bin = "prettier", pkg = "prettier", needs = "npm" },
  javascriptreact = { bin = "prettier", pkg = "prettier", needs = "npm" },
  typescriptreact = { bin = "prettier", pkg = "prettier", needs = "npm" },
  json = { bin = "prettier", pkg = "prettier", needs = "npm" },
  yaml = { bin = "prettier", pkg = "prettier", needs = "npm" },
}

local mason_ready = false
local enabled_lsps = {}

local function setup_mason()
  if mason_ready then
    return
  end
  mason_ready = true
  require("mason").setup()
  require("mason-lspconfig").setup({
    ensure_installed = {},
    -- Conform handles stylua formatting.
    automatic_enable = { exclude = { "stylua" } },
  })
end

--- Lazy-load Mason and install missing `packages`.
local function install_packages(packages)
  if #packages == 0 then
    return
  end
  setup_mason()
  local mti = require("mason-tool-installer")
  mti.setup({ ensure_installed = packages, run_on_start = false })
  mti.check_install(false)
end

vim.api.nvim_create_user_command("Mason", function()
  setup_mason()
  vim.cmd("Mason")
end, { desc = "Open Mason" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = lang_group,
  callback = function(ev)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    map("gd", function()
      Snacks.picker.lsp_definitions()
    end, "Definition")
    map("grr", function()
      Snacks.picker.lsp_references()
    end, "References")
    map("gri", function()
      Snacks.picker.lsp_implementations()
    end, "Implementations")
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = lang_group,
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" then
      return
    end
    local ft = vim.bo[ev.buf].filetype
    local missing = {}

    for _, spec in ipairs(lsp_by_ft[ft] or {}) do
      if not enabled_lsps[spec.server] then
        if has(spec.bin) then
          enabled_lsps[spec.server] = true
          vim.lsp.enable(spec.server)
        elseif not spec.needs or has(spec.needs) then
          table.insert(missing, spec.pkg)
        end
      end
    end

    local fmt = formatter_pkg_by_ft[ft]
    if fmt and not has(fmt.bin) and (not fmt.needs or has(fmt.needs)) then
      table.insert(missing, fmt.pkg)
    end

    install_packages(missing)
  end,
})

local function setup_conform()
  require("conform").setup({
    formatters_by_ft = {
      c = { "clang-format" },
      cpp = { "clang-format" },
      python = { "ruff_organize_imports", "ruff_format" },
      lua = { "stylua" },
      go = { "gofmt" },
      nix = { "nixfmt" },
      javascript = { "prettier" },
      typescript = { "prettier" },
      javascriptreact = { "prettier" },
      typescriptreact = { "prettier" },
      json = { "prettier" },
      yaml = { "prettier" },
    },
    format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    formatters = {
      ["clang-format"] = {
        prepend_args = function(_, ctx)
          if vim.fs.root(ctx.dirname, { ".clang-format", "_clang-format" }) then
            return {}
          end
          return { "--style={BasedOnStyle: LLVM, IndentWidth: 4}" }
        end,
      },
    },
  })
end

vim.api.nvim_create_autocmd("BufWritePre", {
  group = lang_group,
  once = true,
  callback = function(ev)
    setup_conform()
    require("conform").format({ bufnr = ev.buf, timeout_ms = 1000, lsp_format = "fallback" })
  end,
})

local function start_treesitter(buf)
  if vim.api.nvim_buf_is_valid(buf) and pcall(vim.treesitter.start, buf) then
    vim.wo.foldmethod = "expr"
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo.foldlevel = 99
    return true
  end
  return false
end

vim.api.nvim_create_autocmd("FileType", {
  group = lang_group,
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" or start_treesitter(ev.buf) then
      return
    end
    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    if not lang then
      return
    end
    local ts = require("nvim-treesitter")
    if not vim.list_contains(ts.get_available(), lang) then
      return
    end
    if not has("tree-sitter") then
      install_packages({ "tree-sitter-cli" })
      return
    end
    ts.install({ lang }):await(vim.schedule_wrap(function()
      start_treesitter(ev.buf)
    end))
  end,
})
