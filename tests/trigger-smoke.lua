local fixture_dir = assert(vim.env.TWU_TRIGGER_DIR, 'TWU_TRIGGER_DIR is not set')
local original_notify = _G.TWU_ORIGINAL_NOTIFY or vim.notify
local setup_errors = _G.TWU_SMOKE_ERRORS or {}

vim.notify = function(message, level, opts)
  if type(level) == 'number' and level >= vim.log.levels.ERROR then
    table.insert(setup_errors, tostring(message))
  end
  return original_notify(message, level, opts)
end

local function assert_loaded(name)
  assert(require('lze').state(name) == false, name .. ' did not load through its real trigger')
end

local function edit(file)
  vim.cmd.edit(vim.fn.fnameescape(fixture_dir .. '/' .. file))
end

local function close_telescope()
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].filetype == 'TelescopePrompt' then
      require('telescope.actions').close(bufnr)
      assert(
        vim.wait(1000, function()
          return not vim.api.nvim_buf_is_valid(bufnr)
        end, 10),
        'Telescope prompt did not close'
      )
      vim.cmd.stopinsert()
      return
    end
  end
end

local ok, err = xpcall(function()
  local lze = require('lze')

  assert(lze.state('telescope.nvim') == true, 'Telescope was loaded before its key trigger')
  vim.api.nvim_feedkeys(vim.keycode('<leader>.'), 'mx', false)
  assert(
    vim.wait(2000, function()
      return lze.state('telescope.nvim') == false
    end, 10),
    'Telescope key timed out'
  )
  assert_loaded('telescope.nvim')
  assert(vim.fn.exists(':Telescope') == 2, ':Telescope disappeared after its key trigger')
  close_telescope()

  vim.cmd.cd(vim.fn.fnameescape(fixture_dir))
  assert(lze.state('oil.nvim') == true, 'Oil was loaded before its key trigger')
  vim.api.nvim_feedkeys('-', 'mx', false)
  assert(
    vim.wait(2000, function()
      return lze.state('oil.nvim') == false
    end, 10),
    'Oil key timed out'
  )
  assert_loaded('oil.nvim')
  assert(vim.fn.exists(':Oil') == 2, ':Oil disappeared after its key trigger')
  assert(vim.bo.filetype == 'oil', 'Oil key did not open an Oil buffer')
  vim.cmd.enew()

  assert(lze.state('trouble.nvim') == true, 'Trouble was loaded before its key trigger')
  vim.api.nvim_feedkeys(vim.keycode('<leader>xx'), 'mx', false)
  assert(
    vim.wait(2000, function()
      return lze.state('trouble.nvim') == false
    end, 10),
    'Trouble key timed out'
  )
  assert_loaded('trouble.nvim')
  assert(vim.fn.exists(':Trouble') == 2, ':Trouble disappeared after its key trigger')
  vim.cmd('Trouble diagnostics close')

  assert(lze.state('todo-comments.nvim') == true, 'todo-comments.nvim was loaded before its Trouble key')
  local errors_before_todo = #setup_errors
  vim.api.nvim_feedkeys(vim.keycode('<leader>td'), 'mx', false)
  assert(
    vim.wait(2000, function()
      return lze.state('todo-comments.nvim') == false
    end, 10),
    'Trouble todo key did not lazy-load todo-comments.nvim'
  )
  vim.wait(100, function()
    return false
  end, 10)
  assert(
    #setup_errors == errors_before_todo,
    'Trouble todo key emitted an error: ' .. tostring(setup_errors[#setup_errors])
  )
  assert_loaded('todo-comments.nvim')
  vim.cmd('Trouble todo close')

  edit('sample.toml')
  assert(
    vim.wait(2000, function()
      return lze.state('nvim-vtsls') == false
    end, 10),
    'nvim-vtsls BufReadPre trigger timed out'
  )
  assert_loaded('nvim-vtsls')
  assert_loaded('nvim-lspconfig')
  assert(
    vim.wait(1000, function()
      return lze.state('crates.nvim') == false
    end, 10),
    'crates.nvim ft trigger timed out'
  )
  assert_loaded('crates.nvim')

  edit('sample.lua')
  assert(
    vim.wait(1000, function()
      return lze.state('lazydev.nvim') == false
    end, 10),
    'lazydev.nvim ft trigger timed out'
  )
  assert_loaded('lazydev.nvim')

  edit('templates/deployment.yaml')
  assert(vim.bo.filetype == 'helm', 'Helm pattern did not set the helm filetype')
  assert(
    vim.wait(1000, function()
      return lze.state('vim-helm') == false
    end, 10),
    'vim-helm ft trigger timed out'
  )
  assert_loaded('vim-helm')

  edit('sample.css')
  for _, name in ipairs({ 'nvim-colorizer.lua', 'todo-comments.nvim', 'gitsigns.nvim' }) do
    assert(
      vim.wait(1000, function()
        return lze.state(name) == false
      end, 10),
      name .. ' event trigger timed out'
    )
    assert_loaded(name)
  end

  assert(lze.state('fidget.nvim') == true, 'fidget.nvim was loaded before its Telescope extension')
  local fidget_action_ok, fidget_action_err = pcall(vim.cmd, 'Telescope fidget')
  assert(fidget_action_ok, 'Telescope fidget did not lazy-load fidget.nvim: ' .. tostring(fidget_action_err))
  assert_loaded('fidget.nvim')
  close_telescope()

  assert(lze.state('neovim-project') == true, 'neovim-project was loaded before its dashboard action')
  local dashboard_action_ok, dashboard_action_err = pcall(vim.cmd, 'Telescope neovim-project history')
  assert(
    dashboard_action_ok,
    'dashboard sessions action did not lazy-load neovim-project: ' .. tostring(dashboard_action_err)
  )
  assert_loaded('neovim-project')
  close_telescope()

  vim.wait(100, function()
    return false
  end, 10)
  assert(#setup_errors == 0, 'real plugin triggers emitted errors: ' .. table.concat(setup_errors, ' | '))
end, debug.traceback)

for _, client in ipairs(vim.lsp.get_clients()) do
  client:stop(true)
end
vim.notify = original_notify

if ok then
  vim.cmd('qall!')
else
  io.stderr:write('plugin trigger smoke failed: ' .. tostring(err) .. '\n')
  vim.cmd('cquit 1')
end
