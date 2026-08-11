return {
  {
    'venv-selector.nvim',
    cmd = 'VenvSelect',
    keys = { { '<leader>cv', '<cmd>VenvSelect<cr>', desc = 'Select virtual environment' } },
    after = function()
      require('venv-selector').setup({
        settings = { search = { root = { command = 'echo ~/.venv/bin/python' } } },
      })
    end,
  },
}
