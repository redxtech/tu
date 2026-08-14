local label = assert(vim.env.TU_LANGUAGE_LABEL, 'TU_LANGUAGE_LABEL is not set')
local expected_file = assert(vim.env.TU_LANGUAGE_FILE, 'TU_LANGUAGE_FILE is not set')
local expected_filetype = assert(vim.env.TU_LANGUAGE_FILETYPE, 'TU_LANGUAGE_FILETYPE is not set')
local expected_servers = vim.split(assert(vim.env.TU_LANGUAGE_SERVERS, 'TU_LANGUAGE_SERVERS is not set'), ',', {
  plain = true,
  trimempty = true,
})
local original_notify = _G.TU_ORIGINAL_NOTIFY or vim.notify
local setup_errors = _G.TU_SMOKE_ERRORS or {}

vim.notify = function(message, level, opts)
  if type(level) == 'number' and level >= vim.log.levels.ERROR then
    table.insert(setup_errors, tostring(message))
  end
  return original_notify(message, level, opts)
end

local function client_for_buffer(name, bufnr)
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
    if client.name == name and client.initialized then
      return client
    end
  end
end

local ok, err = xpcall(function()
  local bufnr = vim.fn.bufnr(expected_file)
  assert(bufnr >= 0 and vim.api.nvim_buf_is_loaded(bufnr), ('%s did not load %s'):format(label, expected_file))
  assert(
    vim.bo[bufnr].filetype == expected_filetype,
    ('%s activated %s instead of %s'):format(label, vim.bo[bufnr].filetype, expected_filetype)
  )

  if vim.env.TU_LANGUAGE_USER_EVENT and vim.env.TU_LANGUAGE_USER_EVENT ~= '' then
    vim.api.nvim_buf_call(bufnr, function()
      vim.api.nvim_exec_autocmds('User', { pattern = vim.env.TU_LANGUAGE_USER_EVENT })
    end)
  end

  for _, server in ipairs(expected_servers) do
    assert(
      vim.wait(30000, function()
        return client_for_buffer(server, bufnr) ~= nil
      end, 50),
      ('%s did not attach to %s within 30 seconds'):format(server, label)
    )
    local client = assert(client_for_buffer(server, bufnr))
    assert(client.server_capabilities.hoverProvider, server .. ' did not advertise hover support')
  end

  local definition_map = vim.api.nvim_buf_call(bufnr, function()
    return vim.fn.maparg('gd', 'n', false, true)
  end)
  assert(definition_map.buffer == 1, label .. ' did not install the buffer-local gd mapping')
  assert(#setup_errors == 0, label .. ' emitted setup errors: ' .. table.concat(setup_errors, ' | '))
end, debug.traceback)

for _, client in ipairs(vim.lsp.get_clients()) do
  client:stop(true)
end
vim.wait(2000, function()
  return #vim.lsp.get_clients() == 0
end, 20)
vim.notify = original_notify

if ok then
  vim.cmd('qall!')
else
  io.stderr:write(('language smoke failed for %s: %s\n'):format(label, err))
  vim.cmd('cquit 1')
end
