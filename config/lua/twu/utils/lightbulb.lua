return {
  {
    'nvim-lightbulb',
    event = 'BufReadPost',
    after = function()
      require('nvim-lightbulb').setup({ autocmd = { enabled = true } })
    end,
  },
}
