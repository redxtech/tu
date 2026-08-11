local plugin = assert(vim.env.TWU_TEST_PLUGIN, 'TWU_TEST_PLUGIN is not set')
local original_notify = _G.TWU_ORIGINAL_NOTIFY or vim.notify
local setup_errors = _G.TWU_SMOKE_ERRORS or {}

local function split(value)
  if value == nil or value == '' then
    return {}
  end
  return vim.split(value, ',', { plain = true, trimempty = true })
end

vim.notify = function(message, level, opts)
  if type(level) == 'number' and level >= vim.log.levels.ERROR then
    table.insert(setup_errors, tostring(message))
  end
  return original_notify(message, level, opts)
end

local ok, err = xpcall(function()
  local lze = require('lze')
  local state = lze.state(plugin)
  assert(state ~= nil, plugin .. ' is not registered with lze')
  if state == true then
    lze.trigger_load(plugin)
  end
  assert(lze.state(plugin) == false, plugin .. ' did not finish loading')

  -- Process one deferred turn so errors scheduled by an after hook are visible.
  vim.wait(100, function()
    return false
  end, 10)

  for _, dependency in ipairs(split(vim.env.TWU_EXPECT_DEPENDENCIES)) do
    assert(lze.state(dependency) == false, plugin .. ' did not load dependency ' .. dependency)
  end
  for _, module in ipairs(split(vim.env.TWU_EXPECT_MODULES)) do
    local loaded, module_err = pcall(require, module)
    assert(loaded, ('%s failed to require %s: %s'):format(plugin, module, module_err))
  end
  for _, command in ipairs(split(vim.env.TWU_EXPECT_COMMANDS)) do
    assert(vim.fn.exists(':' .. command) == 2, ('%s lost :%s after loading'):format(plugin, command))
  end
  assert(#setup_errors == 0, plugin .. ' emitted setup errors: ' .. table.concat(setup_errors, ' | '))
end, debug.traceback)

vim.notify = original_notify
if ok then
  vim.cmd('qall!')
else
  io.stderr:write(('isolated plugin load failed for %s: %s\n'):format(plugin, err))
  vim.cmd('cquit 1')
end
