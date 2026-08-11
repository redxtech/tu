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
    cmd = { 'NeovimProjectLoad', 'NeovimProjectDiscover', 'NeovimProjectHistory' },
    on_require = { 'neovim-project', 'telescope._extensions.neovim-project' },
    keys = {
      { '<leader>fp', '<cmd>Telescope neovim-project discover<cr>', desc = 'Projects' },
      { '<leader>fh', '<cmd>Telescope neovim-project history<cr>', desc = 'Sessions' },
    },
    before = function()
      vim.opt.sessionoptions = { 'buffers', 'curdir', 'folds', 'globals', 'tabpages', 'winsize' }
    end,
    after = function()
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

      local group = vim.api.nvim_create_augroup('TwuSessions', { clear = true })
      vim.api.nvim_create_autocmd('User', {
        pattern = 'SessionLoadPost',
        group = group,
        callback = function()
          if vim.fn.exists(':BlinkTree') == 2 then
            vim.cmd('BlinkTree open silent')
          end
        end,
      })
    end,
  },
}
