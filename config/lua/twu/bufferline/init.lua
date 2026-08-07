return {
  {
    'bufferline.nvim',
    event = 'DeferredUIEnter',
    keys = {
      { '<leader>bp', '<cmd>BufferLineTogglePin<cr>', desc = 'Pin buffer' },
      { '<leader>bP', '<cmd>BufferLineGroupClose ungrouped<cr>', desc = 'Close unpinned buffers' },
    },
    after = function()
      require('bufferline').setup({
        options = {
          themable = true,
          indicator = { style = 'underline' },
          separator_style = 'slant',
          show_tab_indicators = true,
          numbers = function(opts)
            return opts.raise(opts.ordinal)
          end,
          close_command = 'bdelete! %d',
          middle_mouse_command = 'bdelete! %d',
          right_mouse_command = 'BufferLineTogglePin',
          diagnostics = 'nvim_lsp',
          offsets = {
            {
              filetype = 'blink-tree',
              text = 'Blink Tree',
              text_align = 'left',
              separator = true,
            },
          },
          groups = {
            items = {
              require('bufferline.groups').builtin.pinned,
            },
          },
        },
      })
    end,
  },
}
