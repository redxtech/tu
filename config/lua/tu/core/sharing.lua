return {
  {
    'instant.nvim',
    cmd = {
      'InstantStartSingle',
      'InstantJoinSingle',
      'InstantStartSession',
      'InstantJoinSession',
      'InstantStatus',
      'InstantOpenAll',
      'InstantStartServer',
      'InstantMark',
    },
    before = function()
      vim.g.instant_username = vim.env.USER or 'tu-user'
    end,
  },
  {
    'sharing.nvim',
    keys = {
      { '<leader>ts', '<cmd>Sharing toggle<cr>', desc = 'Toggle sharing features' },
    },
    after = function()
      require('sharing').setup({
        features = { 'relnum' },
      })
    end,
  },
}
