return {
  {
    'telescope.nvim',
    cmd = 'Telescope',
    on_require = { 'telescope' },
    dep_of = { 'neovim-project', 'neogit' },
    keys = {
      { '<leader><space>', '<cmd>Telescope find_files<cr>', desc = 'Find files' },
      { '<leader>.', '<cmd>Telescope buffers sort_mru=true sort_lastused=true<cr>', desc = 'Buffers' },
      { '<leader>:', '<cmd>Telescope command_history<cr>', desc = 'Command history' },
      { '<leader>/', '<cmd>Telescope live_grep<cr>', desc = 'Grep' },
      { '<leader>fr', '<cmd>Telescope oldfiles<cr>', desc = 'Recent files' },
      { '<leader>sb', '<cmd>Telescope current_buffer_fuzzy_find<cr>', desc = 'Search buffer' },
      { '<leader>sd', '<cmd>Telescope diagnostics bufnr=0<cr>', desc = 'Document diagnostics' },
      { '<leader>sD', '<cmd>Telescope diagnostics<cr>', desc = 'Workspace diagnostics' },
      { '<leader>sh', '<cmd>Telescope help_tags<cr>', desc = 'Help pages' },
      { '<leader>sk', '<cmd>Telescope keymaps<cr>', desc = 'Keymaps' },
      { '<leader>sm', '<cmd>Telescope marks<cr>', desc = 'Marks' },
      { '<leader>sr', '<cmd>Telescope resume<cr>', desc = 'Resume search' },
    },
    after = function()
      local actions = require('telescope.actions')
      require('telescope').setup({
        defaults = {
          sorting_strategy = 'ascending',
          layout_strategy = 'center',
          layout_config = {
            prompt_position = 'top',
            scroll_speed = 4,
            center = { width = 0.85, height = 0.85 },
          },
          prompt_prefix = '  ',
          selection_caret = ' ',
          entry_prefix = ' ',
          border = true,
          preview_title = false,
          results_title = false,
          file_ignore_patterns = { 'node_modules', '.git/' },
          mappings = {
            i = {
              ['<C-Left>'] = actions.cycle_history_prev,
              ['<C-Right>'] = actions.cycle_history_next,
              ['<C-Up>'] = actions.preview_scrolling_up,
              ['<C-Down>'] = actions.preview_scrolling_down,
            },
            n = { q = actions.close },
          },
        },
      })
    end,
  },
}
