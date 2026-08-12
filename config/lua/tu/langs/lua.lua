return {
  {
    'lazydev.nvim',
    ft = 'lua',
    after = function()
      require('lazydev').setup({
        library = { { path = 'luvit-meta/library', words = { 'vim%.uv' } } },
      })
    end,
  },
}
