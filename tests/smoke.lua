local original_notify = _G.TU_ORIGINAL_NOTIFY or vim.notify
local setup_errors = _G.TU_SMOKE_ERRORS or {}

local function capture_notify(message, level, opts)
  if type(level) == 'number' and level >= vim.log.levels.ERROR then
    table.insert(setup_errors, tostring(message))
  end

  return original_notify(message, level, opts)
end

local function run_assertions()
  assert(vim.g.tu_config_loaded == true, 'bundled config marker missing')
  assert(vim.diagnostic.config().signs == false, 'diagnostic signs were not disabled before lazy loading')

  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    assert(vim.bo[bufnr].filetype ~= 'blink-tree', 'headless startup opened a BlinkTree buffer')
  end

  local lze = require('lze')
  vim.notify = capture_notify

  -- nvim-vtsls imports lspconfig.util from its after hook. Load it first so
  -- this test proves the dependency edge rather than masking it through the
  -- alphabetical/manual trigger order.
  local vtsls_state = lze.state('nvim-vtsls')
  assert(vtsls_state ~= nil, 'nvim-vtsls is not registered with lze')
  if vtsls_state == true then
    lze.trigger_load('nvim-vtsls')
  end
  assert(pcall(require, 'lspconfig.util'), 'nvim-vtsls did not load nvim-lspconfig first')

  -- The compiled fzy package used to propagate a second, start-loaded copy of
  -- Telescope. That made lze remove its command stub without re-sourcing the
  -- optional package's plugin/telescope.lua when a Telescope key was pressed.
  local telescope_state = lze.state('telescope.nvim')
  assert(telescope_state ~= nil, 'telescope.nvim is not registered with lze')
  if telescope_state == true then
    lze.trigger_load('telescope.nvim')
  end
  assert(vim.fn.exists(':Telescope') == 2, 'Telescope command disappeared after lazy loading')
  assert(vim.fn.maparg('<leader>.', 'n') ~= '', 'Telescope buffer mapping missing')

  local wt_state = lze.state('wt.nvim')
  assert(wt_state ~= nil, 'wt.nvim is not registered with lze')
  if wt_state == true then
    lze.trigger_load('wt.nvim')
  end
  assert(require('telescope').extensions.worktrunk ~= nil, 'wt.nvim Telescope provider was not loaded')

  for _, name in ipairs({
    'dracula.nvim',
    'blink.cmp',
    'blink.pairs',
    'blink.indent',
    'blink.nvim',
    'nvim-snippets',
    'nvim-lspconfig',
    'fastaction.nvim',
    'tiny-code-action.nvim',
    'any-jump.vim',
    'telescope.nvim',
    'telescope-fzy-native.nvim',
    'smart-open.nvim',
    'telescope-zoxide',
    'telescope-repo.nvim',
    'treesj',
    'nvim-spectre',
    'mini.nvim',
    'dashboard-nvim',
    'trouble.nvim',
    'diagflow.nvim',
    'lsp_lines.nvim',
    'efmls-configs-nvim',
    'lsp-format.nvim',
    'flash.nvim',
    'nvim-spider',
    'nvim-navbuddy',
    'nvim-notify',
    'noice.nvim',
    'overseer.nvim',
    'toggleterm.nvim',
    'flatten.nvim',
    'incline.nvim',
    'edgy.nvim',
    'which-key.nvim',
    'filler-begone.nvim',
    'live-rename.nvim',
    'goto-preview',
    'fidget.nvim',
    'satellite.nvim',
    'todo-comments.nvim',
    'nvim-colorizer.lua',
    'helpview.nvim',
    'neovim-session-manager',
    'neovim-project',
    'instant.nvim',
    'sharing.nvim',
    'bufferline.nvim',
    'nvim-navic',
    'lualine.nvim',
    'diffview.nvim',
    'neogit',
    'gitlinker.nvim',
    'gitsigns.nvim',
    'lazydev.nvim',
    'venv-selector.nvim',
    'rustaceanvim',
    'crates.nvim',
    'nvim-ts-autotag',
    'nvim-vtsls',
    'tsc.nvim',
    'vim-helm',
    'nvim-numbertoggle',
    'guess-indent.nvim',
    'tabs-vs-spaces.nvim',
    'oil.nvim',
    'scrollofffraction.nvim',
    'numb.nvim',
    'nix-reaver.nvim',
    'nix-develop.nvim',
    'nvim-silicon',
    'url-open',
    'sort.nvim',
    'better-escape.nvim',
    'screenkey.nvim',
    'nvim-ufo',
    'nvim-lightbulb',
    'nvim-dap',
  }) do
    local state = lze.state(name)
    assert(state ~= nil, name .. ' is not registered with lze')
    if state == true then
      lze.trigger_load(name)
    end
  end

  local original_buffer = vim.api.nvim_get_current_buf()
  local dashboard_buffer = vim.api.nvim_create_buf(false, false)
  local tabs_vs_spaces = require('tabs-vs-spaces')
  tabs_vs_spaces.highlight(false)
  vim.api.nvim_set_current_buf(dashboard_buffer)
  vim.bo[dashboard_buffer].filetype = 'dashboard'
  vim.api.nvim_buf_set_lines(dashboard_buffer, 0, -1, false, { '  space indentation', '\ttab indentation' })
  tabs_vs_spaces.highlight()
  for _, match in ipairs(vim.fn.getmatches()) do
    assert(match.group ~= 'TabsVsSpaces', 'tabs-vs-spaces was enabled in the dashboard')
  end
  vim.api.nvim_set_current_buf(original_buffer)
  vim.api.nvim_buf_delete(dashboard_buffer, { force = true })

  assert(vim.diagnostic.config().virtual_lines == false, 'LSP lines were not disabled by default')
  assert(vim.fn.maparg('<leader>ud', 'n') ~= '', 'verbose diagnostics mapping is missing')
  assert(require('satellite.view').enabled(), 'satellite was disabled by default')
  vim.api.nvim_feedkeys(vim.g.mapleader .. 'ud', 'mx', false)
  assert(vim.diagnostic.config().virtual_lines == true, 'verbose diagnostics mapping did not enable LSP lines')
  assert(vim.diagnostic.config().signs == true, 'verbose diagnostics mapping did not enable diagnostic signs')
  vim.api.nvim_feedkeys(vim.g.mapleader .. 'ud', 'mx', false)
  assert(vim.diagnostic.config().virtual_lines == false, 'verbose diagnostics mapping did not disable LSP lines')
  assert(vim.diagnostic.config().signs == false, 'verbose diagnostics mapping did not disable diagnostic signs')

  -- session manager exposes its command from plugin/session_manager.lua rather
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
    'gitsigns',
    'mini.bufremove',
    'trouble',
    'noice',
    'notify',
    'overseer',
    'toggleterm',
    'oil',
    'ufo',
    'dap',
  }) do
    assert(pcall(require, module), 'failed to require ' .. module)
  end

  for _, executable in ipairs({
    'git',
    'curl',
    'rg',
    'fd',
    'emmylua_ls',
    'lua-language-server',
    'stylua',
    'nil',
    'nixd',
    'nixfmt',
    'efm-langserver',
    'dprint',
    'treefmt',
    'expert',
    'elixir',
    'go',
    'basedpyright-langserver',
    'ruff',
    'gopls',
    'bash-language-server',
    'marksman',
    'rust-analyzer',
    'cargo',
    'rustc',
    'rustfmt',
    'gdb',
    'lldb',
    'debugpy',
    'shellcheck',
    'shellharden',
    'shfmt',
    'terraform',
    'terraform-ls',
    'tflint',
    'yaml-language-server',
    'kubectl',
    'helm_ls',
    'biome',
    'eslint',
    'prettier',
    'prettierd',
    'svelteserver',
    'tailwindcss-language-server',
    'typescript-language-server',
    'vtsls',
    'vue-language-server',
    'taplo',
    'silicon',
    'sm-agent',
  }) do
    assert(vim.fn.executable(executable) == 1, executable .. ' is missing from PATH')
  end

  for _, command in ipairs({
    'BlinkTree',
    'NeovimProjectLoad',
    'NeovimProjectLoadDashboard',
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
    'Trouble',
    'OverseerRun',
    'ToggleTerm',
    'Oil',
    'NixDevelop',
    'NixReaver',
    'Silicon',
    'Screenkey',
    'VenvSelect',
    'TSC',
  }) do
    assert(vim.fn.exists(':' .. command) == 2, command .. ' command missing')
  end

  assert(vim.g.colors_name == 'dracula', 'Dracula colorscheme is not active')
  assert(vim.fn.maparg('<M-j>', 'n') ~= '', 'move-line mapping missing')
  assert(vim.fn.maparg('<M-k>', 'v') ~= '', 'move-block mapping missing')

  for _, server in ipairs({
    'bashls',
    'basedpyright',
    'biome',
    'cssls',
    'dprint',
    'efm',
    'eslint',
    'expert',
    'gopls',
    'graphql',
    'helm_ls',
    'html',
    'jsonls',
    'emmylua_ls',
    'marksman',
    'nil_ls',
    'ruff',
    'svelte',
    'tailwindcss',
    'terraformls',
    'tflint',
    'vtsls',
    'vue_ls',
    'yamlls',
  }) do
    assert(vim.lsp.config[server] ~= nil, server .. ' LSP configuration missing')
  end

  assert(vim.filetype.match({ filename = 'main.tf' }) == 'terraform', 'Terraform filetype detection missing')
  local parser_ok, parser = pcall(vim.treesitter.get_string_parser, 'local value = 1', 'lua')
  assert(parser_ok and parser ~= nil, 'bundled Lua Treesitter parser is unavailable')

  if not vim.api.nvim_get_runtime_file('lsp/emmylua_ls.lua', false)[1] then
    vim.cmd.packadd('nvim-lspconfig')
  end
  assert(vim.api.nvim_get_runtime_file('lsp/emmylua_ls.lua', false)[1], 'nvim-lspconfig is not on the runtime path')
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
      local message = 'tu smoke check failed: ' .. tostring(final_err)
      io.stderr:write(message .. '\n')
      vim.api.nvim_err_writeln(message)
      vim.cmd('cquit 1')
    end
  end, 100)
end

vim.defer_fn(finish, 10)
