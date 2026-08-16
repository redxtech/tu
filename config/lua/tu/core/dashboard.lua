return {
  {
    'dashboard-nvim',
    event = 'VimEnter',
    after = function()
      require('dashboard').setup({
        theme = 'hyper',
        change_to_vcs_root = true,
        config = {
          week_header = { enable = true },
          project = { action = 'NeovimProjectLoadDashboard ' },
          mru = { limit = 6 },
          shortcut = {
            {
              desc = '  new file ',
              group = 'Green',
              action = 'enew',
              key = 'n',
            },
            {
              desc = '  projects ',
              group = 'Cyan',
              action = 'Telescope neovim-project discover',
              key = 'p',
            },
            {
              desc = '  sessions ',
              group = 'Purple',
              action = 'Telescope neovim-project history',
              key = 'h',
            },
            {
              desc = '󱁿  config ',
              group = 'Pink',
              action = 'NeovimProjectLoad ~/Code/twu',
              key = 'c',
            },
            { desc = '󰤆  quit ', group = 'Red', action = 'q', key = 'q' },
          },
        },
      })
    end,
  },
}
