return {
  {
    'telescope.nvim',
    cmd = 'Telescope',
    on_require = { 'telescope', 'telescope.builtin', 'telescope.themes' },
    dep_of = {
      'neovim-project',
      'neogit',
      'tiny-code-action.nvim',
      'goto-preview',
      'nvim-navbuddy',
      'fidget.nvim',
      'telescope-fzy-native.nvim',
      'smart-open.nvim',
      'telescope-zoxide',
      'telescope-repo.nvim',
      'wt.nvim',
    },
    keys = {
      { '<leader>.', '<cmd>Telescope buffers sort_mru=true sort_lastused=true<cr>', desc = 'Buffers' },
      { '<leader>:', '<cmd>Telescope command_history<cr>', desc = 'Command history' },
      { '<leader>/', '<cmd>Telescope live_grep<cr>', desc = 'Grep' },
      { "<leader>'", '<cmd>Telescope registers<cr>', desc = 'Registers' },
      { '<leader>y', '<cmd>Telescope lsp_document_symbols<cr>', desc = 'Document symbols' },
      { '<leader>r', '<cmd>Telescope resume<cr>', desc = 'Resume search' },
      { '<leader><Enter>', '<cmd>Telescope resume<cr>', desc = 'Resume search' },
      { '<leader>ds', '<cmd>Telescope lsp_dynamic_workspace_symbols<cr>', desc = 'Workspace symbols' },
      { '<leader>fr', '<cmd>Telescope oldfiles<cr>', desc = 'Recent files' },
      {
        '<leader>fc',
        function()
          require('telescope.builtin').find_files({ cwd = '~/.config' })
        end,
        desc = 'Find config file',
      },
      { '<leader>gc', '<cmd>Telescope git_commits<cr>', desc = 'Git commits' },
      { '<leader>gs', '<cmd>Telescope git_status<cr>', desc = 'Git status' },
      { '<leader>sa', '<cmd>Telescope autocommands<cr>', desc = 'Autocommands' },
      { '<leader>sb', '<cmd>Telescope current_buffer_fuzzy_find<cr>', desc = 'Search buffer' },
      { '<leader>sc', '<cmd>Telescope command_history<cr>', desc = 'Command history' },
      { '<leader>sC', '<cmd>Telescope commands<cr>', desc = 'Commands' },
      { '<leader>sd', '<cmd>Telescope diagnostics bufnr=0<cr>', desc = 'Document diagnostics' },
      { '<leader>sD', '<cmd>Telescope diagnostics<cr>', desc = 'Workspace diagnostics' },
      { '<leader>sg', '<cmd>Telescope live_grep<cr>', desc = 'Grep' },
      { '<leader>sh', '<cmd>Telescope help_tags<cr>', desc = 'Help pages' },
      { '<leader>sH', '<cmd>Telescope highlights<cr>', desc = 'Highlight groups' },
      { '<leader>sk', '<cmd>Telescope keymaps<cr>', desc = 'Keymaps' },
      { '<leader>sM', '<cmd>Telescope man_pages<cr>', desc = 'Man pages' },
      { '<leader>sm', '<cmd>Telescope marks<cr>', desc = 'Marks' },
      { '<leader>so', '<cmd>Telescope vim_options<cr>', desc = 'Options' },
      { '<leader>cl', '<cmd>Telescope filetypes<cr>', desc = 'Pick language' },
    },
    after = function()
      local actions = require('telescope.actions')
      require('telescope').setup({
        defaults = {
          preview = {
            treesitter = { disable = { 'javascript', 'typescript', 'typescriptreact', 'javascriptreact', 'nix' } },
          },
          scroll_strategy = 'limit',
          sorting_strategy = 'ascending',
          layout_strategy = 'center',
          layout_config = { prompt_position = 'top', scroll_speed = 4, center = { width = 110 } },
          prompt_prefix = '  ',
          selection_caret = ' ',
          entry_prefix = ' ',
          border = true,
          borderchars = {
            prompt = { '─', '│', '─', '│', '┌', '┐', '│', '│' },
            results = { '─', '│', '─', '│', '├', '┤', '┘', '└' },
            preview = { '─', '│', '─', '│', '┌', '┐', '┘', '└' },
          },
          preview_title = false,
          results_title = false,
          file_ignore_patterns = { 'node_modules' },
          get_selection_window = function()
            local windows = vim.api.nvim_list_wins()
            table.insert(windows, 1, vim.api.nvim_get_current_win())
            for _, window in ipairs(windows) do
              if vim.bo[vim.api.nvim_win_get_buf(window)].buftype == '' then
                return window
              end
            end
            return 0
          end,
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
  {
    'telescope-fzy-native.nvim',
    on_plugin = 'telescope.nvim',
    after = function()
      require('telescope').load_extension('fzy_native')
    end,
  },
  {
    'smart-open.nvim',
    on_plugin = 'telescope.nvim',
    keys = {
      {
        '<leader><Space>',
        function()
          require('telescope').extensions.smart_open.smart_open({ cwd_only = true })
        end,
        desc = 'Files',
      },
    },
    after = function()
      require('telescope').load_extension('smart_open')
    end,
  },
  {
    'telescope-zoxide',
    on_plugin = 'telescope.nvim',
    keys = {
      {
        '<leader>fz',
        function()
          require('telescope').extensions.zoxide.list()
        end,
        desc = 'Zoxide',
      },
    },
    after = function()
      require('telescope').load_extension('zoxide')
    end,
  },
  {
    'telescope-repo.nvim',
    on_plugin = 'telescope.nvim',
    keys = {
      {
        '<leader>fg',
        function()
          require('telescope').extensions.repo.list()
        end,
        desc = 'Git repositories',
      },
    },
    after = function()
      require('telescope').load_extension('repo')
    end,
  },
}
