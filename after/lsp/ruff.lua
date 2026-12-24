---@type vim.lsp.Config
return {
  -- Let `ty` handle hover (K).
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
