return {
  {
    'wt.nvim',
    cmd = 'Worktrunk',
    keys = {
      { '<leader>gw', '<cmd>Worktrunk list<cr>', desc = 'List worktrees' },
      { '<leader>gW', '<cmd>Worktrunk create<cr>', desc = 'Create worktree' },
    },
    after = function()
      require('worktrunk').setup({})
      require('telescope').load_extension('worktrunk')
    end,
  },
  {
    'diffview.nvim',
    dep_of = { 'neogit' },
    cmd = {
      'DiffviewOpen',
      'DiffviewClose',
      'DiffviewFileHistory',
      'DiffviewToggleFiles',
      'DiffviewFocusFiles',
      'DiffviewRefresh',
    },
  },
  {
    'neogit',
    cmd = 'Neogit',
    keys = {
      { '<leader>gg', '<cmd>Neogit kind=auto<cr>', desc = 'Open Neogit' },
    },
    after = function()
      require('neogit').setup({
        use_per_project_settings = false,
        console_timeout = 4000,
        integrations = {
          diffview = true,
          telescope = true,
        },
      })
    end,
  },
  {
    'gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    after = function()
      require('gitsigns').setup({
        on_attach = function(bufnr)
          local gitsigns = require('gitsigns')
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end
          map('n', ']c', function()
            if vim.wo.diff then
              vim.cmd.normal({ ']c', bang = true })
            else
              gitsigns.nav_hunk('next')
            end
          end, 'Next git hunk')
          map('n', '[c', function()
            if vim.wo.diff then
              vim.cmd.normal({ '[c', bang = true })
            else
              gitsigns.nav_hunk('prev')
            end
          end, 'Previous git hunk')
          map('n', '<leader>hs', gitsigns.stage_hunk, 'Stage hunk')
          map('n', '<leader>hr', gitsigns.reset_hunk, 'Reset hunk')
          map('v', '<leader>hs', function()
            gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
          end, 'Stage hunk')
          map('v', '<leader>hr', function()
            gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
          end, 'Reset hunk')
          map('n', '<leader>hS', gitsigns.stage_buffer, 'Stage buffer')
          map('n', '<leader>hu', gitsigns.undo_stage_hunk, 'Undo stage hunk')
          map('n', '<leader>hR', gitsigns.reset_buffer, 'Reset buffer')
          map('n', '<leader>hp', gitsigns.preview_hunk, 'Preview hunk')
          map('n', '<leader>hb', function()
            gitsigns.blame_line({ full = true })
          end, 'Blame line')
          map('n', '<leader>tb', gitsigns.toggle_current_line_blame, 'Toggle line blame')
          map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>', 'Select hunk')
        end,
      })
    end,
  },
  {
    'gitlinker.nvim',
    cmd = 'GitLink',
    keys = {
      { '<leader>gyf', '<cmd>GitLink<cr>', mode = { 'n', 'v' }, desc = 'Copy file URL' },
      { '<leader>gof', '<cmd>GitLink!<cr>', mode = { 'n', 'v' }, desc = 'Open file URL' },
      { '<leader>gyb', '<cmd>GitLink current_branch<cr>', mode = { 'n', 'v' }, desc = 'Copy branch URL' },
      { '<leader>gob', '<cmd>GitLink! current_branch<cr>', mode = { 'n', 'v' }, desc = 'Open branch URL' },
      { '<leader>gyr', '<cmd>GitLink default_branch<cr>', mode = { 'n', 'v' }, desc = 'Copy repository URL' },
      { '<leader>gor', '<cmd>GitLink! default_branch<cr>', mode = { 'n', 'v' }, desc = 'Open repository URL' },
      { '<leader>goB', '<cmd>GitLink! blame<cr>', mode = { 'n', 'v' }, desc = 'Open blame URL' },
    },
    after = function()
      require('gitlinker').setup({})
    end,
  },
}
