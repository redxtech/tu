return {
  {
    'flash.nvim',
    keys = {
      {
        's',
        function()
          require('flash').jump()
        end,
        mode = { 'n', 'x', 'o' },
        desc = 'Flash',
      },
      {
        'S',
        function()
          require('flash').treesitter()
        end,
        mode = { 'n', 'x', 'o' },
        desc = 'Flash treesitter',
      },
      {
        'r',
        function()
          require('flash').remote()
        end,
        mode = 'o',
        desc = 'Remote flash',
      },
      {
        'R',
        function()
          require('flash').treesitter_search()
        end,
        mode = { 'o', 'x', 'n' },
        desc = 'Treesitter search',
      },
      {
        '<C-s>',
        function()
          require('flash').toggle()
        end,
        mode = 'c',
        desc = 'Toggle Flash search',
      },
    },
    after = function()
      require('flash').setup({})
    end,
  },
  {
    'nvim-spider',
    event = 'BufEnter',
    keys = {
      {
        'w',
        function()
          require('spider').motion('w')
        end,
        mode = { 'n', 'o', 'x' },
      },
      {
        'e',
        function()
          require('spider').motion('e')
        end,
        mode = { 'n', 'o', 'x' },
      },
      {
        'b',
        function()
          require('spider').motion('b')
        end,
        mode = { 'n', 'o', 'x' },
      },
    },
  },
  {
    'nvim-navbuddy',
    cmd = 'Navbuddy',
    keys = { { '<leader>nv', '<cmd>Navbuddy<cr>', desc = 'Navigate symbols' } },
    after = function()
      require('nvim-navbuddy').setup({ lsp = { auto_attach = true } })
    end,
  },
}
