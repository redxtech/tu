return {
  {
    'rustaceanvim',
    lazy = false,
    before = function()
      vim.g.rustaceanvim = {
        server = { default_settings = { ['rust-analyzer'] = { cargo = { targetDir = true } } } },
      }
    end,
  },
  {
    'crates.nvim',
    ft = 'toml',
    after = function()
      require('crates').setup({
        lsp = { enabled = true, actions = true, completion = true, hover = true },
        completion = { crates = { enabled = true } },
      })
    end,
  },
}
