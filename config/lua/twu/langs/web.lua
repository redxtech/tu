return {
  {
    'nvim-ts-autotag',
    event = 'InsertEnter',
    after = function()
      require('nvim-ts-autotag').setup({})
    end,
  },
  {
    'nvim-vtsls',
    event = { 'BufReadPre', 'BufNewFile' },
    after = function()
      local config = require('vtsls').lspconfig
      local vue_plugin = {
        name = '@vue/typescript-plugin',
        languages = { 'vue' },
        configNamespace = 'typescript',
      }
      config.filetypes = {
        'javascript',
        'javascriptreact',
        'javascript.jsx',
        'typescript',
        'typescriptreact',
        'typescript.tsx',
        'vue',
      }
      config.settings = {
        typescript = {
          preferences = { preferTypeOnlyAutoImports = true },
          workspaceSymbols = { scope = 'currentProject', excludeLibrarySymbols = true },
          tsserver = { globalPlugins = { vue_plugin } },
        },
        vtsls = {
          autoUseWorkspaceTsdk = true,
          experimental = { completion = { enableServerSideFuzzyMatch = true, entriesLimit = 75 } },
          tsserver = { globalPlugins = { vue_plugin } },
        },
      }
      vim.lsp.config('vtsls', config)
      vim.lsp.config('vue_ls', {
        settings = {
          css = { validate = true, lint = { unknownAtRules = 'ignore' } },
          scss = { validate = true, lint = { unknownAtRules = 'ignore' } },
          less = { validate = true, lint = { unknownAtRules = 'ignore' } },
        },
      })
      vim.lsp.enable({ 'vtsls', 'vue_ls' })
    end,
  },
  {
    'tsc.nvim',
    event = 'DeferredUIEnter',
    after = function()
      require('tsc').setup({})
    end,
  },
}
