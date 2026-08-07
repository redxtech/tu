return {
  {
    'supermaven-nvim',
    event = 'InsertEnter',
    after = function()
      require('supermaven-nvim').setup({
        keymaps = {
          accept_suggestion = '<M-i>',
          clear_suggestion = '<M-x>',
          accept_word = '<M-w>',
        },
        ignore_filetypes = { NeogitCommitMessage = true },
        color = { suggestion_color = '#585b70' },
        log_level = 'off',
      })
    end,
  },
}
