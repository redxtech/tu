local function deferred_command(command)
  return function()
    vim.defer_fn(function()
      vim.cmd(command)
    end, 0)
  end
end

return {
  {
    'incline.nvim',
    event = 'DeferredUIEnter',
    after = function()
      require('incline').setup({
        hide = { cursorline = true },
        window = { padding = 0, margin = { horizontal = 0 } },
        render = function(props)
          local path = vim.api.nvim_buf_get_name(props.buf)
          local dirname = vim.fn.fnamemodify(path, ':~:.:h')
          local filename = vim.fn.fnamemodify(path, ':t')
          if filename == '' then
            filename = '[No Name]'
          end

          local severity
          for _, diagnostic in ipairs(vim.diagnostic.get(props.buf)) do
            severity = math.min(severity or 999, diagnostic.severity)
          end
          local group = severity == vim.diagnostic.severity.HINT and 'DiagnosticHint'
            or severity == vim.diagnostic.severity.INFO and 'DiagnosticInfo'
            or severity == vim.diagnostic.severity.WARN and 'DiagnosticWarn'
            or severity == vim.diagnostic.severity.ERROR and 'DiagnosticError'
            or 'Normal'
          local icon, color = require('nvim-web-devicons').get_icon_color(filename)
          return {
            vim.bo[props.buf].modified and { ' ● ', group = 'BufferCurrentMod' } or '',
            icon and { ' ', icon, ' ', guifg = color } or '',
            ' ',
            { filename, group = group },
            ' ',
            { dirname, group = 'Comment' },
            ' ',
          }
        end,
      })
    end,
  },
  {
    'edgy.nvim',
    event = 'DeferredUIEnter',
    after = function()
      require('edgy').setup({
        animate = { enabled = false },
        icons = { closed = '', open = '' },
        wo = { winbar = false },
        options = { left = { size = 35 }, right = { size = 80 } },
        bottom = {
          { ft = 'trouble', title = 'Trouble', size = { height = 0.3 } },
          { ft = 'qf', title = 'QuickFix' },
          {
            ft = 'help',
            size = { height = 20 },
            filter = function(buf)
              return vim.bo[buf].buftype == 'help'
            end,
          },
          {
            ft = 'toggleterm',
            size = { height = 0.3 },
            filter = function(_, win)
              return vim.api.nvim_win_get_config(win).relative == ''
            end,
          },
        },
        left = { { ft = 'blink-tree' } },
        right = {
          {
            ft = 'toggleterm',
            filter = function(_, win)
              return vim.api.nvim_win_get_config(win).relative == ''
            end,
          },
        },
      })
    end,
  },
  {
    'which-key.nvim',
    event = 'VimEnter',
    after = function()
      require('which-key').setup({})
    end,
  },
  { 'filler-begone.nvim', event = 'DeferredUIEnter' },
  {
    'live-rename.nvim',
    keys = {
      {
        '<leader>cr',
        function()
          require('live-rename').rename({ text = '', insert = true })
        end,
        desc = 'Rename',
      },
      {
        '<leader>cR',
        function()
          require('live-rename').rename()
        end,
        desc = 'Rename without insert',
      },
    },
  },
  {
    'goto-preview',
    event = 'DeferredUIEnter',
    after = function()
      require('goto-preview').setup({
        default_mappings = true,
        references = { telescope = require('telescope.themes').get_dropdown({ hide_preview = false }) },
      })
    end,
  },
  {
    'fidget.nvim',
    event = 'DeferredUIEnter',
    on_require = { 'telescope._extensions.fidget' },
    after = function()
      require('fidget').setup({
        notification = { window = { avoid = { 'BlinkTree' }, normal_hl = 'Normal' } },
      })
      require('telescope').load_extension('fidget')
    end,
  },
  {
    'satellite.nvim',
    event = 'DeferredUIEnter',
    after = function()
      require('satellite').setup({})
    end,
  },
  {
    'todo-comments.nvim',
    event = 'BufRead',
    keys = {
      { '<leader>tq', deferred_command('TodoQuickFix'), desc = 'Todos in quickfix' },
      { '<leader>td', deferred_command('Trouble todo'), desc = 'Todos in Trouble' },
    },
    after = function()
      require('todo-comments').setup({
        keywords = {
          FIX = {
            icon = ' ',
            color = 'error',
            alt = { 'fix', 'FIXME', 'fixme', 'BUG', 'bug', 'FIXIT', 'fixit', 'ISSUE', 'issue' },
          },
          TODO = { icon = ' ', color = 'info', alt = { 'todo' } },
          HACK = { icon = ' ', color = 'warning', alt = { 'hack' } },
          WARN = { icon = ' ', color = 'warning', alt = { 'warn', 'WARNING', 'warning', 'XXX', 'xxx' } },
          PERF = {
            icon = ' ',
            alt = { 'perf', 'OPTIM', 'optim', 'PERFORMANCE', 'performance', 'OPTIMIZE', 'optimize' },
          },
          NOTE = { icon = '󰍨 ', color = 'hint', alt = { 'note', 'INFO', 'info' } },
          TEST = {
            icon = '⏲ ',
            color = 'test',
            alt = { 'test', 'TESTING', 'testing', 'PASSED', 'passed', 'FAILED', 'failed' },
          },
        },
      })
    end,
  },
  {
    'nvim-colorizer.lua',
    event = 'BufReadPre',
    after = function()
      require('colorizer').setup({ user_default_options = { mode = 'virtualtext', names = false } })
    end,
  },
  { 'helpview.nvim', lazy = false },
}
