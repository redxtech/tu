return {
  {
    'lualine.nvim',
    on_plugin = { 'dracula.nvim' },
    after = function()
      require('lualine').setup({
        options = {
          icons_enabled = vim.g.have_nerd_font == true,
          theme = 'dracula-nvim',
          globalstatus = true,
          component_separators = { left = '|', right = '|' },
          section_separators = { left = '', right = '' },
          refresh = {
            statusline = 500,
            tabline = 1000,
          },
        },
        sections = {
          lualine_a = { 'mode' },
          lualine_b = { 'branch', 'diff', 'diagnostics' },
          lualine_c = { { 'filename', path = 1 } },
          lualine_x = { 'filesize', 'encoding', 'fileformat', 'filetype' },
          lualine_y = { 'selectioncount', 'progress' },
          lualine_z = { 'location' },
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = { { 'filename', path = 3 } },
          lualine_x = { 'filetype' },
          lualine_y = {},
          lualine_z = {},
        },
        extensions = { 'man', 'quickfix' },
      })
    end,
  },
}
