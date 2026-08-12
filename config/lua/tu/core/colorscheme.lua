return {
  {
    'dracula.nvim',
    lazy = false,
    dep_of = { 'nvim-silicon', 'tiny-devicons-auto-colors.nvim', 'lualine.nvim' },
    after = function()
      require('dracula').setup({
        show_end_of_buffer = true,
        transparent_bg = true,
        italic_comment = true,
        lualine_bg_color = '#44475a',
        overrides = function(colors)
          return {
            Normal = { bg = colors.bg },
            DiffviewDiffAdd = { fg = colors.green, bg = '#003A00' },
          }
        end,
      })
      vim.cmd.colorscheme('dracula')
    end,
  },
}
