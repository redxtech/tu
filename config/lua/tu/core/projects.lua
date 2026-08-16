vim.api.nvim_create_user_command('NeovimProjectLoadDashboard', function(args)
  local project = args.args
  local home = vim.env.HOME
  if home then
    project = project:gsub('^' .. vim.pesc(home), '~')
  end
  vim.cmd('NeovimProjectLoad ' .. vim.fn.fnameescape(project))
end, { nargs = 1 })

return {
  {
    'neovim-session-manager',
    dep_of = { 'neovim-project' },
  },
  {
    'neovim-project',
    lazy = false,
    keys = {
      { '<leader>fp', '<cmd>Telescope neovim-project discover<cr>', desc = 'Projects' },
      { '<leader>fh', '<cmd>Telescope neovim-project history<cr>', desc = 'Sessions' },
    },
    before = function()
      vim.opt.sessionoptions = { 'buffers', 'curdir', 'folds', 'globals', 'tabpages', 'winsize' }
    end,
    after = function()
      local function restore_buffer_state()
        for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(bufnr) and vim.api.nvim_buf_get_name(bufnr) ~= '' then
            vim.api.nvim_buf_call(bufnr, function()
              vim.cmd('filetype detect')
            end)
          end
        end
      end

      local function open_blink_tree()
        if #vim.api.nvim_list_uis() > 0 and vim.fn.exists(':BlinkTree') == 2 then
          vim.cmd('BlinkTree open silent')
        end
      end

      local post_load_scheduled = false
      local function schedule_post_load()
        if post_load_scheduled then
          return
        end

        post_load_scheduled = true
        vim.schedule(function()
          post_load_scheduled = false
          restore_buffer_state()
          open_blink_tree()
        end)
      end

      local group = vim.api.nvim_create_augroup('TuSessions', { clear = true })
      vim.api.nvim_create_autocmd('User', {
        pattern = 'SessionLoadPost',
        group = group,
        callback = schedule_post_load,
      })

      require('neovim-project').setup({
        last_session_on_startup = false,
        projects = {
          '~/Code/*',
          '~/Code/nvim/*',
          '~/Software/*',
          '~/Work/*/*',
        },
        picker = { type = 'telescope' },
        session_manager_opts = {
          autosave_ignore_buftypes = { 'nowrite' },
          autosave_ignore_filetypes = { 'blink-tree' },
        },
      })

      -- the wrapped config initializes after VimEnter, so session manager's
      -- VimEnter hook cannot restore a session unless startup is replayed here.
      require('session_manager').autoload_session()
    end,
  },
}
