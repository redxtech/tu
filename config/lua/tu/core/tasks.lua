return {
  {
    'overseer.nvim',
    keys = {
      { '<leader>or', '<cmd>OverseerRun<cr><cmd>OverseerOpen<cr>', desc = 'Run task' },
      { '<leader>ot', '<cmd>OverseerToggle<cr>', desc = 'Toggle task runner' },
      { '<leader>oo', '<cmd>OverseerOpen<cr>', desc = 'Open task runner' },
    },
    after = function()
      require('overseer').setup({ strategy = 'toggleterm' })
    end,
  },
}
