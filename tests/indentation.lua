local target = assert(vim.env.TU_INDENTATION_FILE, 'TU_INDENTATION_FILE is not set')
local expected = assert(vim.env.TU_EXPECT_INDENTATION, 'TU_EXPECT_INDENTATION is not set')

vim.cmd.edit(vim.fn.fnameescape(target))
local bufnr = vim.api.nvim_get_current_buf()

local function efm_formatter()
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
    if client.name == 'efm' and client.initialized then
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
  local use_spaces = expected == 'spaces'
  assert(
    vim.bo[bufnr].expandtab == use_spaces,
    ('expected %s indentation, got expandtab=%s'):format(expected, vim.bo[bufnr].expandtab)
  )

  assert(
    vim.wait(20000, function()
      return efm_formatter() ~= nil
    end, 50),
    'efm did not attach within 20 seconds'
  )
  local client = assert(efm_formatter())
  assert(
    vim.wait(1000, function()
      return vim.tbl_contains(require('lsp-format').buffers[bufnr] or {}, client.id)
    end, 20),
    'format-on-save did not attach to the indentation test buffer'
  )

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, { 'function example() {', 'return 1', '}' })
  vim.cmd.write()

  local indent = use_spaces and string.rep(' ', vim.bo[bufnr].shiftwidth) or '\t'
  local formatted = vim.fn.readfile(target)
  assert(
    vim.deep_equal(formatted, { 'function example() {', indent .. 'return 1;', '}' }),
    'formatter ignored inferred indentation: ' .. table.concat(formatted, '\\n')
  )
end, debug.traceback)

stop_clients()

if ok then
  vim.cmd('qall!')
else
  io.stderr:write('indentation check failed: ' .. tostring(err) .. '\n')
  vim.cmd('cquit 1')
end
