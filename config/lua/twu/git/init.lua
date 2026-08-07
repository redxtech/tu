return {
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
