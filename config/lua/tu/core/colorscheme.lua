return {
  {
    'dracula.nvim',
    event = 'VimEnter',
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
            NotifyBackground = { bg = colors.bg },
            NeogitDiffAdd = { fg = colors.green, bg = '#003A00' },
            NeogitDiffAddHighlight = { fg = colors.bright_green, bg = '#003A00' },
            DiffviewDiffAdd = { fg = colors.green, bg = '#003A00' },
            BufferOffset = { fg = colors.bright_green, bg = colors.bg },
            BufferCurrentMod = { fg = colors.pink, bold = true },
            BlinkTreeGitAdded = { fg = colors.green },
            BlinkTreeGitConflict = { fg = colors.red },
            BlinkTreeGitModified = { fg = colors.orange },
            BlinkTreeGitRenamed = { fg = colors.cyan },
            BlinkTreeGitStaged = { fg = colors.purple },
            BlinkTreeGitUntracked = { fg = colors.pink },
            BufferLineIndicatorSelected = { fg = colors.purple },
            DiffAdd = { bg = '#283b32' },
            DiffChange = { bg = '#273842' },
            DiffDelete = { bg = '#3d2b2f' },
          }
        end,
      })
      vim.cmd.colorscheme('dracula')
    end,
  },
}
