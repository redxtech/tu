local target = assert(vim.env.TU_FORMAT_ON_SAVE_FILE, 'TU_FORMAT_ON_SAVE_FILE is not set')
vim.cmd.edit(vim.fn.fnameescape(target))
local bufnr = vim.api.nvim_get_current_buf()

local function client_named(name)
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
    if client.name == name and client.initialized then
      return client
    end
  end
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
  assert(
    vim.wait(20000, function()
      return client_named('emmylua_ls') ~= nil and client_named('efm') ~= nil
    end, 50),
    'Lua language servers did not attach within 20 seconds'
  )
  local emmylua = assert(client_named('emmylua_ls'))
  local efm = assert(client_named('efm'))
  local lsp_format = require('lsp-format')
  assert(
    vim.wait(1000, function()
      return vim.tbl_contains(lsp_format.buffers[bufnr] or {}, efm.id)
    end, 20),
    'EFM format-on-save did not attach to the initial buffer'
  )
  assert(
    not vim.tbl_contains(lsp_format.buffers[bufnr] or {}, emmylua.id),
    'emmylua should not be attached to format-on-save while lsp-format forwards internal options'
  )

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, { 'local   value=1', 'return value' })
  local started = vim.uv.hrtime()
  vim.cmd.write()
  local elapsed_ms = (vim.uv.hrtime() - started) / 1e6
  assert(elapsed_ms < 1000, ('format-on-save blocked for %.1fms'):format(elapsed_ms))

  local formatted = vim.fn.readfile(target)
  assert(
    vim.deep_equal(formatted, { 'local value = 1', 'return value' }),
    'the first save reached disk before formatting completed: ' .. table.concat(formatted, '\\n')
  )
end, debug.traceback)

stop_clients()

if ok then
  vim.cmd('qall!')
else
  io.stderr:write('format-on-save check failed: ' .. tostring(err) .. '\n')
  vim.cmd('cquit 1')
end
