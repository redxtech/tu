for name, icon in pairs({ Error = '', Warn = '', Hint = '', Info = '' }) do
  vim.fn.sign_define('DiagnosticSign' .. name, { text = icon, texthl = 'DiagnosticSign' .. name })
end

vim.diagnostic.config({ signs = false, virtual_lines = false })

local function trouble_or_quickfix(direction)
  return function()
    local trouble = require('trouble')
    if trouble.is_open() then
      trouble[direction]({ skip_groups = true, jump = true })
      return
    end
    local ok, err = pcall(vim.cmd[direction == 'next' and 'cnext' or 'cprev'])
    if not ok then
      vim.notify(err, vim.log.levels.ERROR)
    end
  end
end

return {
  {
    'tiny-devicons-auto-colors.nvim',
    event = 'UIEnter',
    on_plugin = { 'dracula.nvim' },
    after = function()
      require('tiny-devicons-auto-colors').setup({})
    end,
  },
  {
    'trouble.nvim',
    dep_of = { 'todo-comments.nvim' },
    keys = {
      { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics' },
      { '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer diagnostics' },
      { '<leader>cs', '<cmd>Trouble symbols toggle<cr>', desc = 'Symbols' },
      { '<leader>cS', '<cmd>Trouble lsp toggle<cr>', desc = 'LSP locations' },
      { '<leader>xL', '<cmd>Trouble loclist toggle<cr>', desc = 'Location list' },
      { '<leader>xQ', '<cmd>Trouble qflist toggle<cr>', desc = 'Quickfix list' },
      { '[q', trouble_or_quickfix('prev'), desc = 'Previous Trouble or quickfix item' },
      { ']q', trouble_or_quickfix('next'), desc = 'Next Trouble or quickfix item' },
    },
    after = function()
      require('trouble').setup({ modes = { lsp = { win = { position = 'right' } } } })
    end,
  },
  {
    'diagflow.nvim',
    event = 'LspAttach',
    keys = {
      {
        '<leader>uD',
        function()
          require('diagflow').toggle()
        end,
        desc = 'Toggle diagflow',
      },
    },
    after = function()
      require('diagflow').setup({ show_borders = true, padding_right = 2 })
    end,
  },
  {
    'lsp_lines.nvim',
    keys = {
      {
        '<leader>ud',
        function()
          local enabled = require('lsp_lines').toggle()
          vim.diagnostic.config({ signs = enabled })
        end,
        desc = 'Toggle verbose diagnostics',
      },
    },
    after = function()
      require('lsp_lines').setup()
    end,
  },
}
