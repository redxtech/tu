local smoke_dir = assert(vim.env.TU_LSP_SMOKE_DIR, 'TU_LSP_SMOKE_DIR is not set')

local function client_for_buffer(name, bufnr)
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
    if client.name == name and client.initialized then
      return client
    end
  end
end

local function assert_lsp(file, filetype, server)
  vim.cmd.edit(vim.fn.fnameescape(smoke_dir .. '/' .. file))
  local bufnr = vim.api.nvim_get_current_buf()

  assert(vim.bo[bufnr].filetype == filetype, file .. ' did not activate the ' .. filetype .. ' filetype')
  assert(vim.lsp.config[server] ~= nil, server .. ' configuration was not registered')
  assert(vim.lsp.is_enabled(server), server .. ' configuration was not enabled')

  local attached = vim.wait(20000, function()
    return client_for_buffer(server, bufnr) ~= nil
  end, 50)
  assert(attached, server .. ' did not initialize and attach within 20 seconds')

  local client = assert(client_for_buffer(server, bufnr), server .. ' client disappeared after attaching')
  assert(client.server_capabilities.hoverProvider, server .. ' did not advertise hover support')

  local definition_map = vim.api.nvim_buf_call(bufnr, function()
    return vim.fn.maparg('gd', 'n', false, true)
  end)
  assert(definition_map.buffer == 1, server .. ' did not install the buffer-local gd mapping')
  assert(definition_map.desc == 'LSP: Goto definition', server .. ' installed an unexpected gd mapping')
end

local function stop_clients()
  for _, client in ipairs(vim.lsp.get_clients()) do
    client:stop(true)
  end
  vim.wait(2000, function()
    return #vim.lsp.get_clients() == 0
  end, 20)
end

local ok, err = xpcall(function()
  vim.cmd.cd(vim.fn.fnameescape(smoke_dir))
  assert_lsp('smoke.lua', 'lua', 'emmylua_ls')
  assert_lsp('smoke.nix', 'nix', 'nil_ls')
end, debug.traceback)

stop_clients()

if ok then
  vim.cmd('qall!')
else
  vim.api.nvim_err_writeln('tu LSP smoke check failed: ' .. tostring(err))
  vim.cmd('cquit 1')
end
