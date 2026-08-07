return {
  {
    'lua_ls',
    lsp = {
      filetypes = { 'lua' },
      settings = {
        Lua = {
          runtime = { version = 'LuaJIT' },
          signatureHelp = { enabled = true },
          diagnostics = {
            globals = { 'vim' },
            disable = { 'missing-fields' },
          },
          workspace = {
            checkThirdParty = false,
            library = vim.api.nvim_get_runtime_file('', true),
          },
          completion = { callSnippet = 'Replace' },
          telemetry = { enabled = false },
        },
      },
    },
  },
  {
    'nixd',
    lsp = {
      filetypes = { 'nix' },
      cmd = { 'nixd' },
      settings = {
        nixd = {
          formatting = { command = { 'nixfmt' } },
          diagnostic = {
            suppress = { 'sema-escaping-with' },
          },
        },
      },
    },
  },
}
