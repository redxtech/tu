return {
  {
    'nvim-notify',
    dep_of = { 'noice.nvim' },
    after = function()
      require('notify').setup({
        stages = 'fade_in_slide_out',
        render = 'wrapped-compact',
        fps = 144,
        minimum_width = 10,
      })
    end,
  },
  {
    'noice.nvim',
    event = 'DeferredUIEnter',
    keys = {
      {
        '<S-Enter>',
        function()
          require('noice').redirect(vim.fn.getcmdline())
        end,
        mode = 'c',
        desc = 'Redirect command line',
      },
      {
        '<leader>snl',
        function()
          require('noice').cmd('last')
        end,
        desc = 'Noice last message',
      },
      {
        '<leader>snh',
        function()
          require('noice').cmd('history')
        end,
        desc = 'Noice history',
      },
      {
        '<leader>sna',
        function()
          require('noice').cmd('all')
        end,
        desc = 'Noice all messages',
      },
      {
        '<leader>snd',
        function()
          require('noice').cmd('dismiss')
        end,
        desc = 'Dismiss messages',
      },
      {
        '<leader>snt',
        function()
          require('noice').cmd('pick')
        end,
        desc = 'Noice picker',
      },
      {
        '<C-f>',
        function()
          if not require('noice.lsp').scroll(4) then
            return '<C-f>'
          end
        end,
        mode = { 'i', 'n', 's' },
        expr = true,
        silent = true,
        desc = 'Scroll forward',
      },
      {
        '<C-b>',
        function()
          if not require('noice.lsp').scroll(-4) then
            return '<C-b>'
          end
        end,
        mode = { 'i', 'n', 's' },
        expr = true,
        silent = true,
        desc = 'Scroll backward',
      },
    },
    after = function()
      require('noice').setup({
        lsp = {
          override = {
            ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
            ['vim.lsp.util.stylize_markdown'] = true,
          },
          progress = { enabled = false },
          signature = { enabled = false },
        },
        notify = { enabled = true },
        routes = {
          {
            filter = {
              event = 'msg_show',
              any = { { find = '%d+L, %d+B' }, { find = '; after #%d+' }, { find = '; before #%d+' } },
            },
            view = 'mini',
          },
        },
        presets = {
          cmdline_output_to_split = true,
          command_palette = true,
          long_message_to_split = true,
          lsp_doc_border = true,
        },
      })
    end,
  },
}
