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
            NeogitDiffAdd = { fg = colors.green, bg = '#003A00' },
            NeogitDiffAddHighlight = { fg = colors.bright_green, bg = '#003A00' },
            DiffviewDiffAdd = { fg = colors.green, bg = '#003A00' },
            TabLineSel = { bg = colors.purple },
          }
        end,
      })
      vim.cmd.colorscheme('dracula')
    end,
  },
}
