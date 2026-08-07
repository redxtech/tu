local original_notify = vim.notify
local setup_errors = {}

local function capture_notify(message, level, opts)
  if type(level) == 'number' and level >= vim.log.levels.ERROR then
    table.insert(setup_errors, tostring(message))
  end

  return original_notify(message, level, opts)
end

local function run_assertions()
  assert(vim.g.twu_config_loaded == true, 'bundled config marker missing')

  local lze = require('lze')
  vim.notify = capture_notify

  for _, name in ipairs({
    'dracula.nvim',
    'blink.cmp',
    'blink.pairs',
    'blink.indent',
    'nvim-lspconfig',
    'telescope.nvim',
    'neovim-session-manager',
    'neovim-project',
    'instant.nvim',
    'sharing.nvim',
    'bufferline.nvim',
    'lualine.nvim',
    'diffview.nvim',
    'neogit',
    'gitlinker.nvim',
  }) do
    if lze.state(name) == true then
      lze.trigger_load(name)
    end
  end

  -- Session manager exposes its command from plugin/session_manager.lua rather
  -- than setup(); source that bundled plugin file without executing a command.
  vim.cmd.packadd('neovim-session-manager')

  for _, module in ipairs({
    'blink',
    'blink.cmp',
    'blink.pairs',
    'blink.indent',
    'telescope',
    'session_manager',
    'neovim-project',
    'instant',
    'sharing',
    'bufferline',
    'lualine',
    'diffview',
    'neogit',
    'gitlinker',
  }) do
    assert(pcall(require, module), 'failed to require ' .. module)
  end

  for _, executable in ipairs({
    'git',
    'curl',
    'rg',
    'fd',
    'lua-language-server',
    'stylua',
    'nixd',
    'nixfmt',
    'sm-agent',
  }) do
    assert(vim.fn.executable(executable) == 1, executable .. ' is missing from PATH')
  end

  for _, command in ipairs({
    'BlinkTree',
    'NeovimProjectLoad',
    'NeovimProjectDiscover',
    'NeovimProjectHistory',
    'SessionManager',
    'Sharing',
    'InstantStartSingle',
    'InstantJoinSingle',
    'InstantStartSession',
    'InstantJoinSession',
    'InstantStatus',
    'InstantOpenAll',
    'InstantStartServer',
    'InstantMark',
  }) do
    assert(vim.fn.exists(':' .. command) == 2, command .. ' command missing')
  end

  assert(vim.g.colors_name == 'dracula', 'Dracula colorscheme is not active')
  if not vim.api.nvim_get_runtime_file('lsp/lua_ls.lua', false)[1] then
    vim.cmd.packadd('nvim-lspconfig')
  end
  assert(vim.api.nvim_get_runtime_file('lsp/lua_ls.lua', false)[1], 'nvim-lspconfig is not on the runtime path')
  assert(
    pcall(function()
      require('ffi').load('libgit2')
    end),
    'libgit2 is unavailable through FFI'
  )

  -- Deliberately bypass lze: its after hook starts the external Supermaven
  -- service, which must not be contacted by this offline smoke check.
  vim.cmd.packadd('supermaven-nvim')
  local binary_path = require('supermaven-nvim.binary.binary_fetcher'):local_binary_path()
  assert(
    binary_path:match('^/nix/store/.+/sm%-agent$'),
    'Supermaven is not using an immutable Nix store agent: ' .. tostring(binary_path)
  )
  assert(vim.fn.filereadable(binary_path) == 1, 'Supermaven agent does not exist: ' .. binary_path)
  assert(vim.fn.executable(binary_path) == 1, 'Supermaven agent is not executable: ' .. binary_path)
  assert(vim.fn.filewritable(binary_path) == 0, 'Supermaven agent is unexpectedly writable: ' .. binary_path)
end

local function finish()
  local ok, err = pcall(run_assertions)

  -- Keep the notification capture installed for another scheduler/defer turn so
  -- errors emitted asynchronously by lze before/after hooks cannot be missed.
  vim.defer_fn(function()
    vim.notify = original_notify

    local final_ok, final_err = pcall(function()
      assert(ok, err)
      assert(#setup_errors == 0, 'plugin setup emitted errors: ' .. table.concat(setup_errors, ' | '))
    end)

    if final_ok then
      vim.cmd('qall')
    else
      vim.api.nvim_err_writeln('twu smoke check failed: ' .. tostring(final_err))
      vim.cmd('cquit 1')
    end
  end, 10)
end

vim.defer_fn(finish, 10)
