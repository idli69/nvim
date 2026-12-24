---@type vim.lsp.Config
return {
  cmd = { "clangd", "--background-index", "--header-insertion=never" },
  before_init = function(params)
    if vim.bo.filetype == "cpp" then
      params.initializationOptions = { fallbackFlags = { "-std=c++20" } }
    end
  end,
}
