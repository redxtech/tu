local function on_attach(_, bufnr)
  local function map(lhs, rhs, desc, mode)
    vim.keymap.set(mode or 'n', lhs, rhs, {
      buffer = bufnr,
      silent = true,
      desc = 'LSP: ' .. desc,
    })
  end

  map('gd', function()
    require('telescope.builtin').lsp_definitions({ reuse_win = true })
  end, 'Goto definition')
  map('gr', function()
    require('telescope.builtin').lsp_references({ reuse_win = true })
  end, 'References')
  map('gI', function()
    require('telescope.builtin').lsp_implementations({ reuse_win = true })
  end, 'Goto implementation')
  map('gy', function()
    require('telescope.builtin').lsp_type_definitions({ reuse_win = true })
  end, 'Goto type definition')
  map('gD', vim.lsp.buf.declaration, 'Goto declaration')
  map('K', vim.lsp.buf.hover, 'Hover')
  map('gK', vim.lsp.buf.signature_help, 'Signature help')
  map('<C-k>', vim.lsp.buf.signature_help, 'Signature help', 'i')
  map('<leader>cA', function()
    vim.lsp.buf.code_action({ context = { only = { 'source' }, diagnostics = {} } })
  end, 'Source action')
  map('<leader>cL', '<cmd>checkhealth vim.lsp<cr>', 'LSP health')
end

return {
  {
    'nvim-lspconfig',
    priority = 50,
    dep_of = { 'nvim-vtsls' },
    lsp = function(plugin)
      local server = vim.tbl_deep_extend('force', {
        capabilities = require('blink.cmp').get_lsp_capabilities(),
      }, plugin.lsp or {})
      vim.lsp.config(plugin.name, server)
      vim.lsp.enable(plugin.name)
    end,
    before = function()
      vim.lsp.config('*', {
        on_attach = on_attach,
      })
    end,
  },
  {
    'fastaction.nvim',
    keys = {
      {
        '<leader>a',
        function()
          require('fastaction').code_action()
        end,
        desc = 'Fast code action',
      },
    },
    after = function()
      require('fastaction').setup({})
    end,
  },
  {
    'tiny-code-action.nvim',
    event = 'LspAttach',
    keys = {
      {
        '<leader>ca',
        function()
          require('tiny-code-action').code_action()
        end,
        desc = 'Code action',
      },
    },
    after = function()
      require('tiny-code-action').setup({})
    end,
  },
  {
    'any-jump.vim',
    keys = { { '<leader>j', '<cmd>AnyJump<cr>', desc = 'Grep references' } },
    before = function()
      vim.g.any_jump_disable_default_keybindings = 1
    end,
  },
}
