return {
  {
    'dashboard-nvim',
    event = 'VimEnter',
    after = function()
      require('dashboard').setup({
        theme = 'hyper',
        config = {
          week_header = { enable = true },
          project = { action = 'NeovimProjectLoadDashboard ' },
          mru = { limit = 6 },
          shortcut = {
            {
              desc = '  projects',
              group = 'Cyan',
              action = 'Telescope neovim-project discover',
              key = 'p',
            },
            {
              desc = '  sessions',
              group = 'Purple',
              action = 'Telescope neovim-project history',
              key = 'h',
            },
            {
              desc = '󱁿  config',
              group = 'Pink',
              action = 'NeovimProjectLoad ~/.config/twu',
              key = 'c',
            },
            { desc = '󰤆 quit', group = 'Red', action = 'q', key = 'q' },
          },
        },
      })
    end,
  },
}
