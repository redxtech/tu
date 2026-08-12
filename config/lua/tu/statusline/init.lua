return {
  {
    'nvim-navic',
    event = 'BufEnter',
    dep_of = { 'lualine.nvim', 'nvim-navbuddy' },
    after = function()
      require('nvim-navic').setup({
        lsp = { auto_attach = true, preference = { 'vue_ls', 'vtsls' } },
        highlight = true,
        click = true,
      })
    end,
  },
  {
    'lualine.nvim',
    event = 'UIEnter',
    on_plugin = { 'dracula.nvim' },
    after = function()
      local nerdtree = require('lualine.extensions.nerdtree')
      require('lualine').setup({
        options = {
          icons_enabled = vim.g.have_nerd_font == true,
          theme = 'dracula-nvim',
          globalstatus = true,
          disabled_filetypes = { 'dashboard' },
          component_separators = { left = '|', right = '|' },
          section_separators = { left = '', right = '' },
          refresh = { statusline = 500, tabline = 1000 },
        },
        sections = {
          lualine_a = { 'mode' },
          lualine_b = { 'branch', 'diff', 'diagnostics' },
          lualine_c = { 'navic' },
          lualine_x = { 'filesize', 'encoding', 'fileformat', { 'filetype', icon = { align = 'right' } } },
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
        extensions = {
          'man',
          'overseer',
          'quickfix',
          'toggleterm',
          'trouble',
          { sections = vim.deepcopy(nerdtree.sections), filetypes = { 'blink-tree' } },
        },
      })
    end,
  },
}
